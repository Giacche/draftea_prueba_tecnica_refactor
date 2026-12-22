import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/config/app_config.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/shared/cache/cached_resource.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

import '../../../helpers/breakable_database.dart';
import '../../../helpers/fake_http.dart';

void main() {
  late BreakableDatabase broken;
  late AppDatabase db;
  late RecordingReporter reporter;
  late DateTime now;
  late CachedResource resource;
  var fetches = 0;

  final cachedAt = DateTime(2026, 1, 2, 12);

  setUp(() {
    broken = BreakableDatabase();
    db = broken.db;
    reporter = RecordingReporter();
    now = cachedAt;
    fetches = 0;
    resource = CachedResource.withClock(db, reporter, () => now);
  });

  tearDown(() => db.close());

  Future<void> seed(String json) => db
      .into(db.jsonCache)
      .insertOnConflictUpdate(
        JsonCacheCompanion.insert(key: 'k', json: json, cachedAt: cachedAt),
      );

  Future<Object?> load(Result<int> remote) async {
    final result = await resource.load<int>(
      key: 'k',
      context: 'test',
      fetch: () async {
        fetches++;
        return remote;
      },
      encode: (v) => '$v',
      decode: int.parse,
    );
    return result.when<Object?>(success: (v) => v, failure: (f) => f);
  }

  Future<String?> stored() async {
    final row = await (db.select(
      db.jsonCache,
    )..where((t) => t.key.equals('k'))).getSingleOrNull();
    return row?.json;
  }

  test('serves a fresh cached value without fetching', () async {
    await seed('7');
    now = cachedAt.add(AppConfig.cacheTtl - const Duration(minutes: 1));

    expect(await load(const Success(1)), const Fetched(7));
    expect(fetches, 0);
  });

  test('fetches on a miss and writes the value back', () async {
    expect(await load(const Success(3)), const Fetched(3));
    await pumpEventQueue();

    expect(await stored(), '3');
  });

  test('refetches once the cache is stale', () async {
    await seed('7');
    now = cachedAt.add(AppConfig.cacheTtl + const Duration(minutes: 1));

    expect(await load(const Success(9)), const Fetched(9));
  });

  test('falls back to the stale value when the network fails', () async {
    await seed('7');
    now = cachedAt.add(AppConfig.cacheTtl + const Duration(days: 1));

    expect(
      await load(const Failed(NetworkFailure())),
      const Fetched(7, isFromCache: true),
    );
  });

  test('never masks a 404 with stale data', () async {
    await seed('7');
    now = cachedAt.add(AppConfig.cacheTtl + const Duration(days: 1));

    expect(
      await load(const Failed(NotFoundFailure())),
      const NotFoundFailure(),
    );
  });

  test('returns the failure when there is nothing cached', () async {
    expect(await load(const Failed(NetworkFailure())), const NetworkFailure());
  });

  test('treats a corrupt entry as a miss and reports it', () async {
    await seed('oops');

    expect(await load(const Success(5)), const Fetched(5));
    expect(reporter.contexts, ['test cache']);
  });

  test('an unreadable store never hides fresh data', () async {
    broken.breakIt();

    expect(await load(const Success(5)), const Fetched(5));
    await pumpEventQueue();
    expect(reporter.contexts, contains('test cache write'));
  });
}
