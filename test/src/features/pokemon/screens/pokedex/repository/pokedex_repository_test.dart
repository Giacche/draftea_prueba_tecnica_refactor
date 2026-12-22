import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/repository/pokedex_repository.dart';
import 'package:pokedex_app/src/shared/cache/cached_resource.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

import '../../../../../../helpers/breakable_database.dart';
import '../../../../../../helpers/fake_http.dart';
import '../../../../../../helpers/pokemon_mocks.dart';

/// Makes reading the pagination metadata hang, like a stuck web worker.
class _HangingMeta extends QueryInterceptor {
  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement.contains('cache_meta')) return Completer<Never>().future;
    return super.runSelect(executor, statement, args);
  }
}

void main() {
  late BreakableDatabase broken;
  late AppDatabase db;
  late FakeHttp http;
  late RecordingReporter reporter;
  late PokedexRepository repository;

  PokedexRepository build(AppDatabase database) {
    final api = apiClientFor(http, reporter);
    return PokedexRepository.withClock(
      api,
      database,
      CachedResource(database, reporter),
      reporter,
      DateTime.now,
    );
  }

  /// Serves the window the request asks for, out of [total] Pokémon.
  void servePages({int total = 100}) {
    http.on('/pokemon', (options) {
      final offset = options.queryParameters['offset'] as int;
      final limit = options.queryParameters['limit'] as int;
      final count = (total - offset).clamp(0, limit);
      return jsonBody(
        pageJson(
          offset + 1,
          count,
          total: total,
          hasNext: offset + limit < total,
        ),
      );
    });
  }

  setUp(() {
    broken = BreakableDatabase();
    db = broken.db;
    http = FakeHttp();
    reporter = RecordingReporter();
    repository = build(db);
  });

  tearDown(() => db.close());

  group('getPage', () {
    test('returns remote data and writes it through to the cache', () async {
      http.json('/pokemon', listJson);

      final result = await repository.getPage(offset: 0, limit: 2);

      final fetched = result.valueOrNull!;
      expect(fetched.isFromCache, isFalse);
      expect(fetched.data.items.map((e) => e.id), [1, 2]);
      expect(fetched.data.hasMore, isTrue);
      await pumpEventQueue();
      expect((await repository.getDownloaded()).valueOrNull, hasLength(2));
    });

    test('still returns remote data when the cache write fails', () async {
      http.json('/pokemon', listJson);
      broken.breakIt();

      final result = await repository.getPage(offset: 0, limit: 2);

      expect(result.valueOrNull, isNotNull);
      await pumpEventQueue();
      expect(reporter.contexts, contains('Pokemon - cache write'));
    });

    test('falls back to the cached window when offline', () async {
      servePages();
      await repository.getPage(offset: 0, limit: 20);
      await repository.getPage(offset: 20, limit: 20);
      await pumpEventQueue();
      http.offlineEverywhere();

      final result = await repository.getPage(offset: 20, limit: 20);

      final fetched = result.valueOrNull!;
      expect(fetched.isFromCache, isTrue);
      expect(fetched.data.items.first.id, 21);
      expect(fetched.data.items, hasLength(20));
      expect(fetched.data.hasMore, isTrue);
    });

    test('reports hasMore false when the cached window is the last', () async {
      servePages();
      await repository.getPage(offset: 80, limit: 20);
      await pumpEventQueue();
      http.offlineEverywhere();

      final result = await repository.getPage(offset: 80, limit: 20);

      expect(result.valueOrNull!.data.hasMore, isFalse);
    });

    test(
      'returns the network failure when offline and nothing is cached',
      () async {
        final result = await repository.getPage(offset: 0, limit: 20);

        expect(result.failureOrNull, const NetworkFailure());
      },
    );

    test('maps server errors and still tries the cache', () async {
      http.json('/pokemon', <String, dynamic>{}, status: 503);

      final result = await repository.getPage(offset: 0, limit: 20);

      expect(result.failureOrNull, const ServerFailure(statusCode: 503));
    });

    test('does not mask a 404 with cached data', () async {
      servePages();
      await repository.getPage(offset: 0, limit: 20);
      await pumpEventQueue();
      http.json('/pokemon', <String, dynamic>{}, status: 404);

      final result = await repository.getPage(offset: 0, limit: 20);

      expect(result.failureOrNull, const NotFoundFailure());
    });

    test('reports and maps an unexpected payload to UnknownFailure', () async {
      http.json('/pokemon', {'unexpected': true});

      final result = await repository.getPage(offset: 0, limit: 20);

      expect(result.failureOrNull, const UnknownFailure());
      expect(reporter.contexts, contains('Pokemon - List'));
    });
  });

  group('cache read budget', () {
    test('gives up when the metadata read never finishes', () {
      fakeAsync((async) {
        final hanging = AppDatabase.forTesting(
          NativeDatabase.memory().interceptWith(_HangingMeta()),
        );
        final slow = build(hanging);
        servePages();
        unawaited(slow.getPage(offset: 0, limit: 20));
        async
          ..flushMicrotasks()
          ..elapse(const Duration(milliseconds: 100));
        http.offlineEverywhere();

        Object? failure;
        unawaited(
          slow
              .getPage(offset: 0, limit: 20)
              .then((r) => failure = r.failureOrNull),
        );
        async.elapse(const Duration(seconds: 2));
        expect(failure, isNull, reason: 'still inside the limit');
        async.elapse(const Duration(seconds: 2));

        expect(failure, isA<NetworkFailure>());
      });
    });
  });

  group('getDownloaded', () {
    test('returns the stored summaries without touching the network', () async {
      servePages();
      await repository.getPage(offset: 20, limit: 20);
      await repository.getPage(offset: 0, limit: 20);
      await pumpEventQueue();
      final before = http.requests.length;

      final result = await repository.getDownloaded();

      expect(result.valueOrNull!.first.id, 1);
      expect(result.valueOrNull, hasLength(40));
      expect(http.requests, hasLength(before));
    });

    test('maps a storage error to a failure and reports it', () async {
      broken.breakIt();

      final result = await repository.getDownloaded();

      expect(result.failureOrNull, isA<CacheFailure>());
      expect(reporter.contexts, ['Pokemon - Downloaded']);
    });
  });

  group('getIdsByType', () {
    test('returns the ids of that type ignoring alternate forms', () async {
      http.json('/type/electric/', typeJson);

      final result = await repository.getIdsByType('electric');

      expect(result.valueOrNull!.data, {25});
    });

    test('serves the saved ids when the network drops', () async {
      http.json('/type/electric/', typeJson);
      await repository.getIdsByType('electric');
      await pumpEventQueue();
      http.offlineEverywhere();

      final result = await repository.getIdsByType('electric');

      expect(result.valueOrNull!.data, {25});
    });
  });
}
