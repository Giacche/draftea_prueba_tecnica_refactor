import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_search_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_search_state.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/use_case/pokedex_use_case.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

import '../../../../../../helpers/pokemon_mocks.dart';

class _MockPokedex extends Mock implements PokedexUseCase;

class _MockFavorites extends Mock implements FavoritesUseCase;

const _debounce = Duration(milliseconds: 20);

void main() {
  late _MockPokedex pokedex;
  late _MockFavorites favoritesUseCase;
  late StreamController<List<PokemonSummaryModel>> favorites;
  late PokemonSearchCubit cubit;

  /// Types and waits until the debounce has fired and the search finished.
  Future<void> type(String text) async {
    await cubit.setQuery(text);
    await Future<void>.delayed(_debounce * 3);
  }

  setUp(() {
    pokedex = _MockPokedex();
    favoritesUseCase = _MockFavorites();
    favorites = StreamController<List<PokemonSummaryModel>>.broadcast();
    when(favoritesUseCase.watch).thenAnswer((_) => favorites.stream);
    when(() => pokedex.getDownloaded()).thenAnswer(
      (_) async => const Success([bulbasaurSummary, pikachuSummary]),
    );
    cubit = PokemonSearchCubit(pokedex, favoritesUseCase)..debounce = _debounce;
  });

  tearDown(() async {
    await cubit.close();
    await favorites.close();
  });

  test('is inactive and reads nothing until a filter is set', () {
    expect(cubit.state.isActive, isFalse);
    verifyNever(() => pokedex.getDownloaded());
  });

  test('filters the downloaded Pokémon by name', () async {
    await type('pika');

    expect(cubit.state.status, PokemonSearchStatus.ready);
    expect(cubit.state.results, [pikachuSummary]);
  });

  group('debounce', () {
    test('keeps the text at once but waits for a pause to search', () async {
      await cubit.setQuery('pika');

      expect(cubit.state.query, 'pika');
      expect(cubit.state.status, PokemonSearchStatus.idle);
      verifyNever(() => pokedex.getDownloaded());

      await Future<void>.delayed(_debounce * 3);
      expect(cubit.state.results, [pikachuSummary]);
    });

    test('searches once for a burst of keystrokes', () async {
      await cubit.setQuery('p');
      await cubit.setQuery('pi');
      await cubit.setQuery('pik');
      await Future<void>.delayed(_debounce * 3);

      verify(() => pokedex.getDownloaded()).called(1);
      expect(cubit.state.results, [pikachuSummary]);
    });

    test('an empty query is applied immediately', () async {
      await type('pika');
      await cubit.setQuery('');

      expect(cubit.state.isActive, isFalse);
      expect(cubit.state.results, isEmpty);
    });

    test('a filter chip cancels a pending search', () async {
      await cubit.setQuery('pika');
      await cubit.toggleFavoritesOnly();
      await Future<void>.delayed(_debounce * 3);

      verifyNever(() => pokedex.getDownloaded());
    });
  });

  test(
    'never goes to the network for the list, only the local store',
    () async {
      await type('p');
      await type('pi');

      verify(() => pokedex.getDownloaded()).called(2);
      verifyNever(() => pokedex.getIdsByType(any()));
    },
  );

  test('filters by type and caches the ids per type', () async {
    when(() => pokedex.getIdsByType('electric'))
        .thenAnswer((_) async => const Success(Fetched({25})));

    await cubit.selectType('electric');
    expect(cubit.state.results, [pikachuSummary]);

    await cubit.selectType('electric');
    expect(cubit.state.type, isNull);
    await cubit.selectType('electric');

    verify(() => pokedex.getIdsByType('electric')).called(1);
  });

  test('a type only lists Pokémon that are already downloaded', () async {
    when(() => pokedex.getIdsByType('electric'))
        .thenAnswer((_) async => const Success(Fetched({25, 135})));

    await cubit.selectType('electric');

    expect(cubit.state.results.map((p) => p.id), [25]);
  });

  test('type and favorites are mutually exclusive', () async {
    when(() => pokedex.getIdsByType('electric'))
        .thenAnswer((_) async => const Success(Fetched({25})));

    await cubit.selectType('electric');
    await cubit.toggleFavoritesOnly();
    expect(cubit.state.favoritesOnly, isTrue);
    expect(cubit.state.type, isNull);

    await cubit.selectType('electric');
    expect(cubit.state.favoritesOnly, isFalse);
    expect(cubit.state.type, 'electric');
  });

  test('combines query and type', () async {
    when(() => pokedex.getIdsByType('grass'))
        .thenAnswer((_) async => const Success(Fetched({1})));

    await cubit.selectType('grass');
    await type('pika');

    expect(cubit.state.results, isEmpty);
    expect(cubit.state.status, PokemonSearchStatus.ready);
  });

  test('favorites only reads no downloads and follows changes', () async {
    await cubit.toggleFavoritesOnly();
    expect(cubit.state.results, isEmpty);

    favorites.add([pikachuSummary]);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.results, [pikachuSummary]);
    verifyNever(() => pokedex.getDownloaded());
  });

  test('exposes a failure and recovers on retry', () async {
    when(() => pokedex.getDownloaded()).thenAnswer(
      (_) async => const Failed<List<PokemonSummaryModel>>(CacheFailure()),
    );

    await type('pika');
    expect(cubit.state.status, PokemonSearchStatus.failure);
    expect(cubit.state.failure, const CacheFailure());

    when(() => pokedex.getDownloaded())
        .thenAnswer((_) async => const Success([pikachuSummary]));
    await cubit.retry();

    expect(cubit.state.status, PokemonSearchStatus.ready);
    expect(cubit.state.results, [pikachuSummary]);
  });

  test('flags a type filter served from the cache', () async {
    when(
      () => pokedex.getIdsByType('electric'),
    ).thenAnswer((_) async => const Success(Fetched({25}, isFromCache: true)));

    await cubit.selectType('electric');

    expect(cubit.state.isFromCache, isTrue);
  });

  test('clear resets every filter', () async {
    await type('pika');
    await cubit.toggleFavoritesOnly();
    await cubit.clear();

    expect(cubit.state, const PokemonSearchState());
  });
}
