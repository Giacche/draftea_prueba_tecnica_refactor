import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/cubit/pokemon_search_state.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/models/pokemon_filter.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/use_case/pokedex_use_case.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

/// Search by name or number plus type and favorites filters. It only looks at
/// the Pokémon already downloaded (read from the local store, no network), so
/// it is instant and works offline. Typing is debounced.
@lazySingleton
class PokemonSearchCubit extends Cubit<PokemonSearchState> {
  new(this._useCase, this._favorites) : super(const PokemonSearchState()) {
    _subscription = _favorites.watch().listen((items) {
      _favoriteItems = items;
      if (state.favoritesOnly) unawaited(_recompute());
    });
  }

  final PokedexUseCase _useCase;
  final FavoritesUseCase _favorites;
  late final StreamSubscription<List<PokemonSummaryModel>> _subscription;

  var _favoriteItems = <PokemonSummaryModel>[];
  final _typeIds = <String, Set<int>>{};
  final _typesFromCache = <String>{};
  Timer? _debounce;

  /// How long to wait after the last keystroke before searching.
  @visibleForTesting
  Duration debounce = const Duration(milliseconds: 500);

  /// Lets a slow request be ignored when a newer filter has been applied.
  var _generation = 0;

  /// The text is stored right away; the search runs once typing pauses. An
  /// empty query is applied immediately.
  Future<void> setQuery(String query) async {
    _debounce?.cancel();
    emit(state.copyWith(query: query));
    if (query.trim().isEmpty) {
      await _recompute();
    } else {
      _debounce = Timer(debounce, () => unawaited(_recompute()));
    }
  }

  /// Selecting the active type again clears it. Type and favorites are
  /// mutually exclusive; the text query combines with either.
  Future<void> selectType(String? type) async {
    _debounce?.cancel();
    // Filter chips are a single choice: picking a type drops favorites.
    emit(
      state.copyWith(
        type: state.type == type ? null : type,
        favoritesOnly: false,
      ),
    );
    await _recompute();
  }

  Future<void> toggleFavoritesOnly() async {
    _debounce?.cancel();
    emit(state.copyWith(favoritesOnly: !state.favoritesOnly, type: null));
    await _recompute();
  }

  Future<void> clear() async {
    _debounce?.cancel();
    emit(const PokemonSearchState());
    await _recompute();
  }

  Future<void> retry() {
    _debounce?.cancel();
    return _recompute();
  }

  Future<void> _recompute() async {
    final generation = ++_generation;
    if (!state.isActive) {
      _emit(state.copyWith(status: PokemonSearchStatus.idle, results: []));
      return;
    }

    final type = state.type;
    final needsType = type != null && !_typeIds.containsKey(type);
    if (needsType) {
      _emit(state.copyWith(status: PokemonSearchStatus.loading, failure: null));
      final failure = await _loadType(type);
      if (generation != _generation) return;
      if (failure != null) return _fail(failure);
    }

    var source = _favoriteItems;
    if (!state.favoritesOnly) {
      final downloaded = await _useCase.getDownloaded();
      if (generation != _generation) return;
      final items = downloaded.valueOrNull;
      if (items == null) return _fail(downloaded.failureOrNull!);
      source = items;
    }

    _emit(
      state.copyWith(
        status: PokemonSearchStatus.ready,
        failure: null,
        isFromCache: type != null && _typesFromCache.contains(type),
        results: PokemonFilter.apply(
          source,
          query: state.query,
          ids: type == null ? null : _typeIds[type],
        ),
      ),
    );
  }

  Future<Failure?> _loadType(String type) async {
    final result = await _useCase.getIdsByType(type);
    final fetched = result.valueOrNull;
    if (fetched == null) return result.failureOrNull;
    _typeIds[type] = fetched.data;
    if (fetched.isFromCache) _typesFromCache.add(type);
    return null;
  }

  void _fail(Failure failure) => _emit(
    state.copyWith(
      status: PokemonSearchStatus.failure,
      failure: failure,
      results: [],
    ),
  );

  void _emit(PokemonSearchState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _subscription.cancel();
    await super.close();
  }
}
