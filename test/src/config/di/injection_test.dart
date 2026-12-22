import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/config/database/app_database.dart';
import 'package:pokedex_app/src/config/di/injection.dart';
import 'package:pokedex_app/src/config/http_client/connectivity_service.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_detail_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_species_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_list_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_search_cubit.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/use_case/pokedex_use_case.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/cubit/theme_cubit.dart';
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart';

class _OfflineConnectivity implements ConnectivityService {
  @override
  Stream<bool> get onlineChanges => const Stream.empty();
}

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies();
    await getIt.unregister<AppDatabase>();
    getIt
      ..registerSingleton<AppDatabase>(
        AppDatabase.forTesting(NativeDatabase.memory()),
      )
      ..allowReassignment = true
      ..registerSingleton<ConnectivityService>(_OfflineConnectivity());
  });

  tearDown(() async {
    await getIt<AppDatabase>().close();
    await getIt.reset();
  });

  test('every use case resolves to its repository', () {
    expect(getIt<PokedexUseCase>(), isA<PokedexUseCase>());
    expect(getIt<DetailUseCase>(), isA<DetailUseCase>());
    expect(getIt<FavoritesUseCase>(), isA<FavoritesUseCase>());
    expect(getIt<ThemeUseCase>(), isA<ThemeUseCase>());
  });

  test('every cubit can be built with the real dependency graph', () async {
    final cubits = [
      getIt<PokemonListCubit>(),
      getIt<PokemonSearchCubit>(),
      getIt<PokemonDetailCubit>(),
      getIt<PokemonSpeciesCubit>(),
      getIt<FavoritesCubit>(),
      getIt<ThemeCubit>(),
    ];

    expect(cubits, hasLength(6));
    for (final cubit in cubits) {
      await cubit.close();
    }
  });
}
