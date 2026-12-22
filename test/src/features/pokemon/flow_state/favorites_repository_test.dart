import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_repository.dart';

import '../../../../helpers/breakable_database.dart';
import '../../../../helpers/fake_http.dart';
import '../../../../helpers/pokemon_mocks.dart';

void main() {
  late BreakableDatabase broken;
  late AppDatabase db;
  late RecordingReporter reporter;
  late FavoritesRepository repository;
  var now = DateTime(2026);

  setUp(() {
    now = DateTime(2026);
    broken = BreakableDatabase();
    db = broken.db;
    reporter = RecordingReporter();
    repository = FavoritesRepository.withClock(db, reporter, () => now);
  });

  tearDown(() => db.close());

  test('adds a Pokémon that is not a favorite yet', () async {
    await repository.toggle(pikachuSummary);

    expect(await repository.watch().first, [pikachuSummary]);
  });

  test('removes a Pokémon that already is a favorite', () async {
    await repository.toggle(pikachuSummary);
    await repository.toggle(pikachuSummary);

    expect(await repository.watch().first, isEmpty);
  });

  test('lists the most recently added first', () async {
    await repository.toggle(bulbasaurSummary);
    now = DateTime(2026, 1, 2);
    await repository.toggle(pikachuSummary);

    expect((await repository.watch().first).map((p) => p.id), [25, 1]);
  });

  test('reports a storage error instead of throwing', () async {
    broken.breakIt();

    await repository.toggle(pikachuSummary);

    expect(reporter.contexts, ['Pokemon - Favorite toggle']);
  });
}
