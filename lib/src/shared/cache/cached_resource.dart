import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/config/app_config.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/config/observability/error_reporter.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

/// Cache policy shared by every resource read whole: serve a fresh cached
/// copy, otherwise go to the network and fall back to the stale copy when it
/// fails. A 404 is never masked by old data.
@lazySingleton
class CachedResource {
  new(this._db, this._reporter) : _now = DateTime.now;

  @visibleForTesting
  new withClock(this._db, this._reporter, this._now);

  static const _readTimeout = Duration(seconds: 3);

  final AppDatabase _db;
  final ErrorReporter _reporter;
  final DateTime Function() _now;

  Future<Result<Fetched<T>>> load<T>({
    required String key,
    required String context,
    required Future<Result<T>> Function() fetch,
    required String Function(T value) encode,
    required T Function(String json) decode,
  }) async {
    final cached = await _readCached(key, context, decode);

    if (cached != null && _isFresh(cached.cachedAt)) {
      return Success(Fetched(cached.value));
    }

    final remote = await fetch();
    switch (remote) {
      case Success(:final value):
        unawaited(_write(key, context, () => encode(value)));
        return Success(Fetched(value));
      case Failed(:final failure):
        if (cached != null && failure is! NotFoundFailure) {
          return Success(Fetched(cached.value, isFromCache: true));
        }
        return Failed(failure);
    }
  }

  Future<({T value, DateTime cachedAt})?> _readCached<T>(
    String key,
    String context,
    T Function(String json) decode,
  ) async {
    try {
      final row =
          await (_db.select(_db.jsonCache)..where((t) => t.key.equals(key)))
              .getSingleOrNull()
              .timeout(_readTimeout);
      if (row == null) return null;
      return (value: decode(row.json), cachedAt: row.cachedAt);
    } on Object catch (e, st) {
      // A corrupt or unreadable entry is just a miss.
      _reporter.report('$context cache', e, st);
      return null;
    }
  }

  Future<void> _write(
    String key,
    String context,
    String Function() encode,
  ) async {
    try {
      await _db
          .into(_db.jsonCache)
          .insertOnConflictUpdate(
            JsonCacheCompanion.insert(
              key: key,
              json: encode(),
              cachedAt: _now(),
            ),
          );
    } on Object catch (e, st) {
      _reporter.report('$context cache write', e, st);
    }
  }

  bool _isFresh(DateTime cachedAt) =>
      _now().difference(cachedAt) < AppConfig.cacheTtl;
}
