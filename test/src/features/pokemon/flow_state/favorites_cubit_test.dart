import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';

import '../../../../helpers/pokemon_mocks.dart';

class _MockFavorites extends Mock implements FavoritesUseCase;

void main() {
  late StreamController<List<PokemonSummaryModel>> stream;
  late _MockFavorites useCase;
  late FavoritesCubit cubit;

  setUpAll(() => registerFallbackValue(pikachuSummary));

  setUp(() {
    stream = StreamController<List<PokemonSummaryModel>>.broadcast();
    useCase = _MockFavorites();
    when(useCase.watch).thenAnswer((_) => stream.stream);
    when(() => useCase.toggle(any())).thenAnswer((_) async {});
    cubit = FavoritesCubit(useCase);
  });

  tearDown(() async {
    await cubit.close();
    await stream.close();
  });

  test('mirrors the stored favorites', () async {
    stream.add([pikachuSummary]);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.items, [pikachuSummary]);
    expect(cubit.state.contains(25), isTrue);
    expect(cubit.state.contains(1), isFalse);
  });

  test('delegates toggling to the use case', () async {
    await cubit.toggle(pikachuSummary);

    verify(() => useCase.toggle(pikachuSummary)).called(1);
  });
}
