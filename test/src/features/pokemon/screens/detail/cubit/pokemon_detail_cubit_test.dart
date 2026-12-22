import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_detail_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_detail_state.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_detail_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

import '../../../../../../helpers/pokemon_mocks.dart';

class _MockDetailUseCase extends Mock implements DetailUseCase;

void main() {
  late _MockDetailUseCase useCase;
  late PokemonDetailCubit cubit;

  setUp(() {
    useCase = _MockDetailUseCase();
    cubit = PokemonDetailCubit(useCase);
  });

  tearDown(() => cubit.close());

  test('starts loading', () {
    expect(cubit.state, const PokemonDetailState.loading());
  });

  test('emits loading then success', () async {
    when(() => useCase.getDetail(25))
        .thenAnswer((_) async => const Success(Fetched(pikachuDetail)));

    final expectation = expectLater(
      cubit.stream,
      emitsInOrder([
        const PokemonDetailState.loading(),
        const PokemonDetailSuccess(detail: pikachuDetail),
      ]),
    );
    await cubit.load(25);
    await expectation;
  });

  test('exposes that the detail came from the cache', () async {
    when(() => useCase.getDetail(25)).thenAnswer(
      (_) async => const Success(
        Fetched<PokemonDetailModel>(pikachuDetail, isFromCache: true),
      ),
    );

    await cubit.load(25);

    expect(
      cubit.state,
      const PokemonDetailSuccess(detail: pikachuDetail, isFromCache: true),
    );
  });

  test('emits failure and can retry successfully', () async {
    when(() => useCase.getDetail(25))
        .thenAnswer((_) async => const Failed(NotFoundFailure()));
    await cubit.load(25);
    expect(cubit.state, const PokemonDetailState.failure(NotFoundFailure()));

    when(() => useCase.getDetail(25))
        .thenAnswer((_) async => const Success(Fetched(pikachuDetail)));
    await cubit.load(25);
    expect(cubit.state, isA<PokemonDetailSuccess>());
  });
}
