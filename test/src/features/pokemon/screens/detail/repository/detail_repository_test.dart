import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/config/app_config.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/repository/detail_repository.dart';
import 'package:pokedex_app/src/shared/cache/cached_resource.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

import '../../../../../../helpers/breakable_database.dart';
import '../../../../../../helpers/fake_http.dart';
import '../../../../../../helpers/pokemon_mocks.dart';

void main() {
  late BreakableDatabase broken;
  late AppDatabase db;
  late FakeHttp http;
  late RecordingReporter reporter;
  late DateTime now;
  late DetailRepository repository;

  setUp(() {
    broken = BreakableDatabase();
    db = broken.db;
    http = FakeHttp();
    reporter = RecordingReporter();
    now = DateTime(2026, 1, 2, 12);
    repository = DetailRepository.withClock(
      apiClientFor(http, reporter),
      db,
      CachedResource.withClock(db, reporter, () => now),
      reporter,
      () => now,
    );
  });

  tearDown(() => db.close());

  /// Fetches Pikachu online so it ends up in the local store.
  Future<void> visitPikachu() async {
    http.json('/pokemon/25/', detailJson);
    await repository.getDetail(25);
    await pumpEventQueue();
  }

  group('getDetail', () {
    test('serves a fresh cache entry without calling the network', () async {
      await visitPikachu();
      now = now.add(const Duration(hours: 1));
      http.offlineEverywhere();

      final result = await repository.getDetail(25);

      expect(result.valueOrNull!.data.name, 'pikachu');
      expect(result.valueOrNull!.isFromCache, isFalse);
      expect(http.count('/pokemon/25/'), 1);
    });

    test('refetches and overwrites a stale entry (remote wins)', () async {
      await visitPikachu();
      now = now.add(AppConfig.cacheTtl);
      http.json('/pokemon/25/', {...detailJson, 'name': 'raichu'});

      final result = await repository.getDetail(25);
      await pumpEventQueue();
      http.offlineEverywhere();

      expect(result.valueOrNull!.data.name, 'raichu');
      expect((await repository.getDetail(25)).valueOrNull!.data.name, 'raichu');
    });

    test('maps the payload when nothing is cached', () async {
      http.json('/pokemon/25/', detailJson);

      final result = await repository.getDetail(25);

      final fetched = result.valueOrNull!;
      expect(fetched.isFromCache, isFalse);
      expect(fetched.data.imageUrl, 'https://img.test/art.png');
    });

    test('serves the stale entry flagged as cache when offline', () async {
      await visitPikachu();
      now = now.add(const Duration(days: 3));
      http.offlineEverywhere();

      final result = await repository.getDetail(25);

      expect(result.valueOrNull!.data.name, 'pikachu');
      expect(result.valueOrNull!.isFromCache, isTrue);
    });

    test('keeps every field when it comes back from the store', () async {
      await visitPikachu();
      final online = (await repository.getDetail(25)).valueOrNull!.data;
      now = now.add(const Duration(days: 3));
      http.offlineEverywhere();

      final offline = (await repository.getDetail(25)).valueOrNull!.data;

      expect(offline, online);
    });

    test('fails when offline and nothing is cached', () async {
      final result = await repository.getDetail(25);

      expect(result.failureOrNull, const NetworkFailure());
    });

    test('maps 404 to NotFoundFailure even with a stale entry', () async {
      await visitPikachu();
      now = now.add(const Duration(days: 3));
      http.json('/pokemon/25/', <String, dynamic>{}, status: 404);

      final result = await repository.getDetail(25);

      expect(result.failureOrNull, const NotFoundFailure());
    });

    test('ignores a broken store and goes to the network', () async {
      http.json('/pokemon/25/', detailJson);
      broken.breakIt();

      final result = await repository.getDetail(25);

      expect(result.valueOrNull, isNotNull);
      expect(reporter.contexts, contains('Pokemon - Detail cache'));
    });
  });

  group('getSpecies', () {
    setUp(() => http.json('/pokemon-species/25/', speciesJson));

    test('attaches the resolved evolution chain', () async {
      http.json('/evolution-chain/10/', evolutionChainJson);

      final species = (await repository.getSpecies(25)).valueOrNull!.data;

      expect(species.evolutionChain?.name, 'pichu');
      expect(species.genus('en'), 'Mouse Pokémon');
    });

    test('still succeeds when only the chain fails', () async {
      final species = (await repository.getSpecies(25)).valueOrNull!.data;

      expect(species.evolutionChain, isNull);
      expect(species.description('en'), isNotNull);
    });

    test('maps a failed request to a failure', () async {
      http.json('/pokemon-species/25/', <String, dynamic>{}, status: 404);

      expect(
        (await repository.getSpecies(25)).failureOrNull,
        const NotFoundFailure(),
      );
    });

    test('serves the saved species, chain included, when offline', () async {
      http.json('/evolution-chain/10/', evolutionChainJson);
      final online = (await repository.getSpecies(25)).valueOrNull!.data;
      await pumpEventQueue();
      now = now.add(const Duration(days: 3));
      http.offlineEverywhere();

      final result = await repository.getSpecies(25);

      expect(result.valueOrNull!.isFromCache, isTrue);
      expect(result.valueOrNull!.data, online);
    });
  });
}
