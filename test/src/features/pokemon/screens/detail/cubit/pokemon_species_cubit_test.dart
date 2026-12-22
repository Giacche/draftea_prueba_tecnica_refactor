import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_species_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_species_state.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_species_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

class _MockDetailUseCase extends Mock implements DetailUseCase;

void main() {
  const species = PokemonSpeciesModel(
    descriptions: {'en': 'text'},
    genera: {'en': 'Mouse Pokémon'},
    isLegendary: false,
    isMythical: false,
  );
  late _MockDetailUseCase useCase;
  late PokemonSpeciesCubit cubit;

  setUp(() {
    useCase = _MockDetailUseCase();
    cubit = PokemonSpeciesCubit(useCase);
  });

  tearDown(() => cubit.close());

  test('emits loading then success', () async {
    when(() => useCase.getSpecies(25))
        .thenAnswer((_) async => const Success(Fetched(species)));

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder([
        const PokemonSpeciesState.loading(),
        const PokemonSpeciesSuccess(species: species),
      ]),
    );
    await cubit.load(25);
    await expectation;
  });

  test('emits a failure', () async {
    when(() => useCase.getSpecies(25))
        .thenAnswer((_) async => const Failed(NetworkFailure()));

    await cubit.load(25);

    expect(cubit.state, const PokemonSpeciesState.failure(NetworkFailure()));
  });
}
