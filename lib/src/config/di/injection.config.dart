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
import 'package:pokedex_app/features/pokemon/data/datasources/favorites_local_data_source.dart'
    as _i243;
import 'package:pokedex_app/features/pokemon/data/datasources/json_cache_data_source.dart'
    as _i385;
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_local_data_source.dart'
    as _i623;
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_remote_data_source.dart'
    as _i775;
import 'package:pokedex_app/features/pokemon/data/repositories/cached_resource.dart'
    as _i383;
import 'package:pokedex_app/features/pokemon/data/repositories/favorites_repository_impl.dart'
    as _i751;
import 'package:pokedex_app/features/pokemon/data/repositories/pokemon_insights_repository_impl.dart'
    as _i35;
import 'package:pokedex_app/features/pokemon/data/repositories/pokemon_repository_impl.dart'
    as _i255;
import 'package:pokedex_app/features/pokemon/domain/favorites_repository.dart'
    as _i451;
import 'package:pokedex_app/features/pokemon/domain/pokemon_insights_repository.dart'
    as _i221;
import 'package:pokedex_app/features/pokemon/domain/pokemon_repository.dart'
    as _i214;
import 'package:pokedex_app/features/pokemon/domain/usecases/get_downloaded_pokemon.dart'
    as _i956;
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_detail.dart'
    as _i951;
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_ids_by_type.dart'
    as _i31;
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_page.dart'
    as _i374;
import 'package:pokedex_app/features/pokemon/domain/usecases/get_pokemon_species.dart'
    as _i322;
import 'package:pokedex_app/features/pokemon/domain/usecases/toggle_favorite.dart'
    as _i171;
import 'package:pokedex_app/features/pokemon/domain/usecases/watch_favorites.dart'
    as _i798;
import 'package:pokedex_app/src/config/database/app_database.dart' as _i764;
import 'package:pokedex_app/src/config/di/injection.dart' as _i68;
import 'package:pokedex_app/src/config/http_client/connectivity_service.dart'
    as _i364;
import 'package:pokedex_app/src/config/observability/error_reporter.dart'
    as _i1037;
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_cubit.dart'
    as _i739;
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_detail_cubit.dart'
    as _i149;
import 'package:pokedex_app/src/features/pokemon/screens/detail/cubit/pokemon_species_cubit.dart'
    as _i681;
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_list_cubit.dart'
    as _i964;
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_search_cubit.dart'
    as _i781;
import 'package:pokedex_app/src/features/settings/screens/theme/cubit/theme_cubit.dart'
    as _i703;
import 'package:pokedex_app/src/features/settings/screens/theme/repository/theme_local_data_source.dart'
    as _i540;
import 'package:pokedex_app/src/features/settings/screens/theme/repository/theme_repository.dart'
    as _i354;
import 'package:pokedex_app/src/features/settings/screens/theme/use_case/theme_use_case.dart'
    as _i628;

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
    gh.lazySingleton<_i775.PokemonRemoteDataSource>(
      () => _i775.PokemonRemoteDataSourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i385.JsonCacheDataSource>(
      () => _i385.JsonCacheDataSourceImpl(gh<_i764.AppDatabase>()),
    );
    gh.lazySingleton<_i623.PokemonLocalDataSource>(
      () => _i623.PokemonLocalDataSourceImpl(gh<_i764.AppDatabase>()),
    );
    gh.lazySingleton<_i540.SettingsLocalDataSource>(
      () => _i540.SettingsLocalDataSourceImpl(gh<_i764.AppDatabase>()),
    );
    gh.lazySingleton<_i243.FavoritesLocalDataSource>(
      () => _i243.FavoritesLocalDataSourceImpl(gh<_i764.AppDatabase>()),
    );
    gh.lazySingleton<_i383.CachedResource>(
      () => _i383.CachedResource(
        gh<_i385.JsonCacheDataSource>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i451.FavoritesRepository>(
      () => _i751.FavoritesRepositoryImpl(
        gh<_i243.FavoritesLocalDataSource>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i628.SettingsRepository>(
      () => _i354.SettingsRepositoryImpl(
        gh<_i540.SettingsLocalDataSource>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.lazySingleton<_i703.ThemeCubit>(
      () => _i703.ThemeCubit(gh<_i628.SettingsRepository>()),
    );
    gh.lazySingleton<_i214.PokemonRepository>(
      () => _i255.PokemonRepositoryImpl(
        gh<_i775.PokemonRemoteDataSource>(),
        gh<_i623.PokemonLocalDataSource>(),
        gh<_i1037.ErrorReporter>(),
      ),
    );
    gh.factory<_i956.GetDownloadedPokemon>(
      () => _i956.GetDownloadedPokemon(gh<_i214.PokemonRepository>()),
    );
    gh.lazySingleton<_i951.GetPokemonDetail>(
      () => _i951.GetPokemonDetail(gh<_i214.PokemonRepository>()),
    );
    gh.lazySingleton<_i374.GetPokemonPage>(
      () => _i374.GetPokemonPage(gh<_i214.PokemonRepository>()),
    );
    gh.lazySingleton<_i221.PokemonInsightsRepository>(
      () => _i35.PokemonInsightsRepositoryImpl(
        gh<_i775.PokemonRemoteDataSource>(),
        gh<_i383.CachedResource>(),
      ),
    );
    gh.factory<_i171.ToggleFavorite>(
      () => _i171.ToggleFavorite(gh<_i451.FavoritesRepository>()),
    );
    gh.factory<_i798.WatchFavorites>(
      () => _i798.WatchFavorites(gh<_i451.FavoritesRepository>()),
    );
    gh.lazySingleton<_i739.FavoritesCubit>(
      () => _i739.FavoritesCubit(
        gh<_i798.WatchFavorites>(),
        gh<_i171.ToggleFavorite>(),
      ),
    );
    gh.lazySingleton<_i964.PokemonListCubit>(
      () => _i964.PokemonListCubit(
        gh<_i374.GetPokemonPage>(),
        gh<_i364.ConnectivityService>(),
      ),
    );
    gh.factory<_i31.GetPokemonIdsByType>(
      () => _i31.GetPokemonIdsByType(gh<_i221.PokemonInsightsRepository>()),
    );
    gh.factory<_i322.GetPokemonSpecies>(
      () => _i322.GetPokemonSpecies(gh<_i221.PokemonInsightsRepository>()),
    );
    gh.factory<_i149.PokemonDetailCubit>(
      () => _i149.PokemonDetailCubit(gh<_i951.GetPokemonDetail>()),
    );
    gh.factory<_i681.PokemonSpeciesCubit>(
      () => _i681.PokemonSpeciesCubit(gh<_i322.GetPokemonSpecies>()),
    );
    gh.lazySingleton<_i781.PokemonSearchCubit>(
      () => _i781.PokemonSearchCubit(
        gh<_i956.GetDownloadedPokemon>(),
        gh<_i31.GetPokemonIdsByType>(),
        gh<_i798.WatchFavorites>(),
      ),
    );
    return this;
  }
}

class _$CoreModule extends _i68.CoreModule {}
