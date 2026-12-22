import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/app_config.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/config/http_client/api_client.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/evolution_node_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_detail_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_species_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_stat_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart';
import 'package:pokedex_app/src/shared/cache/cached_resource.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

/// Cache policy
/// - Details: cache-first while fresh (< [AppConfig.cacheTtl]); otherwise
///   network-first, falling back to the stale entry if the remote fails.
/// - Species and evolution chains: cached whole with the same TTL policy.
@LazySingleton(as: DetailUseCase)
class DetailRepository implements DetailUseCase {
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
  Future<Result<Fetched<PokemonDetailModel>>> getDetail(int id) async {
    final cached = await _readDetail(id);
    if (cached != null && _isFresh(cached.cachedAt)) {
      return Success(Fetched(cached.detail));
    }

    final result = await _api.get(
      '/pokemon/$id/',
      context: 'Pokemon - Detail',
      fromJson: PokemonDetailModel.fromApi,
    );
    switch (result) {
      case Success(:final value):
        unawaited(_saveDetail(value));
        return Success(Fetched(value));
      case Failed(:final failure):
        if (cached != null && failure is! NotFoundFailure) {
          return Success(Fetched(cached.detail, isFromCache: true));
        }
        return Failed(failure);
    }
  }

  @override
  Future<Result<Fetched<PokemonSpeciesModel>>> getSpecies(int id) {
    return _cache.load<PokemonSpeciesModel>(
      key: 'species/$id',
      context: 'Pokemon - Species',
      encode: (species) => jsonEncode(species.toJson()),
      decode: (json) => PokemonSpeciesModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      ),
      fetch: () async {
        final result = await _api.get(
          '/pokemon-species/$id/',
          context: 'Pokemon - Species',
          fromJson: (json) => (
            PokemonSpeciesModel.fromApi(json),
            PokemonSpeciesModel.evolutionChainIdOf(json),
          ),
        );
        switch (result) {
          case Failed(:final failure):
            return Failed(failure);
          case Success(value: (final species, final chainId)):
            // The chain is best-effort: species text is still worth showing.
            final chain = chainId == null ? null : await _chain(chainId);
            return Success(species.withChain(chain));
        }
      },
    );
  }

  Future<EvolutionNodeModel?> _chain(int id) async {
    final result = await _api.get(
      '/evolution-chain/$id/',
      context: 'Pokemon - Evolution chain',
      fromJson: (json) =>
          EvolutionNodeModel.fromApi(json['chain'] as Map<String, dynamic>),
    );
    return result.valueOrNull;
  }

  Future<({PokemonDetailModel detail, DateTime cachedAt})?> _readDetail(
    int id,
  ) async {
    try {
      final row =
          await (_db.select(_db.pokemonDetails)..where((t) => t.id.equals(id)))
              .getSingleOrNull()
              .timeout(_cacheReadTimeout);
      if (row == null) return null;
      final stats = (jsonDecode(row.statsJson) as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final detail = PokemonDetailModel(
        id: row.id,
        name: row.name,
        imageUrl: row.imageUrl,
        heightDm: row.height,
        weightHg: row.weight,
        types: (jsonDecode(row.typesJson) as List<dynamic>).cast<String>(),
        stats: [for (final s in stats) PokemonStatModel.fromJson(s)],
        abilities: (jsonDecode(row.abilitiesJson) as List<dynamic>)
            .cast<String>(),
      );
      return (detail: detail, cachedAt: row.cachedAt);
    } on Object catch (e, st) {
      _reporter.report('Pokemon - Detail cache', e, st);
      return null;
    }
  }

  bool _isFresh(DateTime cachedAt) =>
      _now().difference(cachedAt) < AppConfig.cacheTtl;

  /// Persisting is best-effort and off the critical path: fresh data is
  /// returned without waiting for the write, and a failure never hides it.
  Future<void> _saveDetail(PokemonDetailModel detail) async {
    try {
      await _db
          .into(_db.pokemonDetails)
          .insertOnConflictUpdate(
            PokemonDetailsCompanion.insert(
              id: Value(detail.id),
              name: detail.name,
              imageUrl: detail.imageUrl,
              height: detail.heightDm,
              weight: detail.weightHg,
              typesJson: jsonEncode(detail.types),
              statsJson: jsonEncode([for (final s in detail.stats) s.toJson()]),
              abilitiesJson: jsonEncode(detail.abilities),
              cachedAt: _now(),
            ),
          );
    } on Object catch (e, st) {
      _reporter.report('Pokemon - cache write', e, st);
    }
  }
}
