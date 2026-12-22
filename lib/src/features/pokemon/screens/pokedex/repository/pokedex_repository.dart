import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/config/http_client/api_client.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/models/pokemon_page_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/use_case/pokedex_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/utils/pokemon_url.dart';
import 'package:pokedex_app/src/shared/cache/cached_resource.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

/// Ids from this number up are alternate forms (Mega, Gigantamax, ...) that
/// have no species page of their own.
const _firstFormId = 10000;

const _totalCountKey = 'total_count';

/// Cache policy
/// - Pages: network-first. A successful response is written through to the
///   local store; if the remote fails, the same window is read back by global
///   position. The remote always wins over cached data.
/// - Type membership: cached whole with the shared TTL policy.
@LazySingleton(as: PokedexUseCase)
class PokedexRepository implements PokedexUseCase {
  new(this._api, this._db, this._cache, this._reporter) : _now = DateTime.now;

  @visibleForTesting
  new withClock(this._api, this._db, this._cache, this._reporter, this._now);

  /// Persistence must never block the UI for long (e.g. a stuck web worker).
  static const _cacheReadTimeout = Duration(seconds: 3);

  final ApiClient _api;
  final AppDatabase _db;
  final CachedResource _cache;
  final ErrorReporter _reporter;
  final DateTime Function() _now;

  @override
  Future<Result<Fetched<PokemonPageModel>>> getPage({
    required int offset,
    required int limit,
  }) async {
    final result = await _api.get(
      '/pokemon',
      context: 'Pokemon - List',
      queryParameters: {'limit': limit, 'offset': offset},
      fromJson: PokemonPageModel.fromApi,
    );
    switch (result) {
      case Success(:final value):
        unawaited(_savePage(offset, value));
        return Success(Fetched(value));
      case Failed(:final failure):
        return await _pageFromCache(
          offset: offset,
          limit: limit,
          remote: failure,
        );
    }
  }

  Future<Result<Fetched<PokemonPageModel>>> _pageFromCache({
    required int offset,
    required int limit,
    required Failure remote,
  }) async {
    // A missing resource is a real answer, not an outage: do not mask it.
    if (remote is NotFoundFailure) return Failed(remote);
    try {
      // One budget for the whole cache read, metadata included.
      final (cached, total) = await (() async {
        final rows = await _window(offset, limit);
        if (rows.isEmpty) return (rows, null);
        return (rows, await _totalCount());
      })().timeout(_cacheReadTimeout);
      if (cached.isEmpty) return Failed(remote);
      return Success(
        Fetched(
          PokemonPageModel(
            items: cached,
            hasMore: total != null && offset + cached.length < total,
            totalCount: total,
          ),
          isFromCache: true,
        ),
      );
    } on Object catch (e, st) {
      _reporter.report('Pokemon - List cache', e, st);
      return Failed(remote);
    }
  }

  @override
  Future<Result<List<PokemonSummaryModel>>> getDownloaded() async {
    try {
      final rows =
          await (_db.select(_db.pokemonSummaries)
                ..orderBy([(t) => OrderingTerm.asc(t.position)]))
              .get()
              .timeout(_cacheReadTimeout);
      return Success([for (final r in rows) _summary(r)]);
    } on Object catch (e, st) {
      _reporter.report('Pokemon - Downloaded', e, st);
      return const Failed(CacheFailure());
    }
  }

  @override
  Future<Result<Fetched<Set<int>>>> getIdsByType(String type) {
    return _cache.load<Set<int>>(
      key: 'type/$type',
      context: 'Pokemon - Type',
      encode: (ids) => jsonEncode(ids.toList()),
      decode: (json) => (jsonDecode(json) as List<dynamic>).cast<int>().toSet(),
      fetch: () => _api.get(
        '/type/$type/',
        context: 'Pokemon - Type',
        fromJson: _idsOfType,
      ),
    );
  }

  Set<int> _idsOfType(Map<String, dynamic> json) {
    final ids = <int>{};
    for (final entry in json['pokemon'] as List<dynamic>? ?? const []) {
      final pokemon =
          (entry as Map<String, dynamic>)['pokemon'] as Map<String, dynamic>;
      final id = pokemonIdFromUrl(pokemon['url'] as String);
      if (id < _firstFormId) ids.add(id);
    }
    return ids;
  }

  Future<List<PokemonSummaryModel>> _window(int offset, int limit) async {
    final query = _db.select(_db.pokemonSummaries)
      ..where(
        (t) =>
            t.position.isBiggerOrEqualValue(offset) &
            t.position.isSmallerThanValue(offset + limit),
      )
      ..orderBy([(t) => OrderingTerm.asc(t.position)]);
    return [for (final r in await query.get()) _summary(r)];
  }

  Future<int?> _totalCount() async {
    final row = await (_db.select(
      _db.cacheMeta,
    )..where((t) => t.key.equals(_totalCountKey))).getSingleOrNull();
    return row == null ? null : int.tryParse(row.value);
  }

  PokemonSummaryModel _summary(PokemonSummaryRow r) =>
      PokemonSummaryModel(id: r.id, name: r.name, imageUrl: r.imageUrl);

  /// Persisting is best-effort and off the critical path: fresh data is
  /// returned without waiting for the write, and a failure never hides it.
  Future<void> _savePage(int offset, PokemonPageModel page) async {
    try {
      final now = _now();
      await _db.transaction(() async {
        await _db.batch((batch) {
          batch.insertAllOnConflictUpdate(_db.pokemonSummaries, [
            for (var i = 0; i < page.items.length; i++)
              PokemonSummariesCompanion.insert(
                id: Value(page.items[i].id),
                name: page.items[i].name,
                imageUrl: page.items[i].imageUrl,
                position: offset + i,
                cachedAt: now,
              ),
          ]);
        });
        await _db
            .into(_db.cacheMeta)
            .insertOnConflictUpdate(
              CacheMetaCompanion.insert(
                key: _totalCountKey,
                value: '${page.totalCount}',
              ),
            );
      });
    } on Object catch (e, st) {
      _reporter.report('Pokemon - cache write', e, st);
    }
  }
}
