// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:pokedex_app/src/config/database/app_database.dart' as _i764;
import 'package:pokedex_app/src/config/di/injection.dart' as _i68;
import 'package:pokedex_app/src/config/http_client/api_client.dart' as _i688;
import 'package:pokedex_app/src/config/http_client/connectivity_service.dart'
    as _i364;
import 'package:pokedex_app/src/config/observability/error_reporter.dart'
    as _i1037;
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_cubit.dart'
    as _i739;
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_repository.dart'
    as _i438;
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart'
    as _i60;
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_detail_cubit.dart'
    as _i149;
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_species_cubit.dart'
    as _i681;
import 'package:pokedex_app/src/features/pokemon/screens/detail/repository/detail_repository.dart'
    as _i125;
import 'package:pokedex_app/src/features/pokemon/screens/detail/use_case/detail_use_case.dart'
    as _i1073;
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_list_cubit.dart'
    as _i964;
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_search_cubit.dart'
    as _i781;
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/repository/pokedex_repository.dart'
    as _i48;
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/use_case/pokedex_use_case.dart'
    as _i736;
import 'package:pokedex_app/src/features/settings/screens/theme/cubit/theme_cubit.dart'
    as _i703;
import 'package:pokedex_app/src/features/settings/screens/theme/repository/theme_repository.dart'
    as _i354;
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart'
    as _i628;
import 'package:pokedex_app/src/shared/cache/cached_resource.dart' as _i422;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final coreModule = _$CoreModule();
    gh.lazySingleton<_i361.Dio>(() => coreModule.dio);
    gh.lazySingleton<_i764.AppDatabase>(() => coreModule.database);
    gh.lazySingleton<_i1037.ErrorReporter>(
      () => _i1037.DeveloperLogErrorReporter(),
    );
    gh.lazySingleton<_i364.ConnectivityService>(
      () => _i364.ConnectivityPlusService(),
    );
    gh.lazySingleton<_i688.ApiClient>(
      () => _i688.ApiClient(gh<_i361.Dio>(), gh<_i1037.ErrorReporter>()),
    );
    gh.lazySingleton<_i422.CachedResource>(
      () => _i422.CachedResource(
        gh<_i764.AppDatabase>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i628.ThemeUseCase>(
      () => _i354.ThemeRepository(
        gh<_i764.AppDatabase>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i60.FavoritesUseCase>(
      () => _i438.FavoritesRepository(
        gh<_i764.AppDatabase>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i1073.DetailUseCase>(
      () => _i125.DetailRepository(
        gh<_i688.ApiClient>(),
        gh<_i764.AppDatabase>(),
        gh<_i422.CachedResource>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i739.FavoritesCubit>(
      () => _i739.FavoritesCubit(gh<_i60.FavoritesUseCase>()),
    );
    gh.lazySingleton<_i736.PokedexUseCase>(
      () => _i48.PokedexRepository(
        gh<_i688.ApiClient>(),
        gh<_i764.AppDatabase>(),
        gh<_i422.CachedResource>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i964.PokemonListCubit>(
      () => _i964.PokemonListCubit(
        gh<_i736.PokedexUseCase>(),
        gh<_i364.ConnectivityService>(),
      ),
    );
    gh.factory<_i149.PokemonDetailCubit>(
      () => _i149.PokemonDetailCubit(gh<_i1073.DetailUseCase>()),
    );
    gh.factory<_i681.PokemonSpeciesCubit>(
      () => _i681.PokemonSpeciesCubit(gh<_i1073.DetailUseCase>()),
    );
    gh.lazySingleton<_i703.ThemeCubit>(
      () => _i703.ThemeCubit(gh<_i628.ThemeUseCase>()),
    );
    gh.lazySingleton<_i781.PokemonSearchCubit>(
      () => _i781.PokemonSearchCubit(
        gh<_i736.PokedexUseCase>(),
        gh<_i60.FavoritesUseCase>(),
      ),
    );
    return this;
  }
}

class _$CoreModule extends _i68.CoreModule {}
