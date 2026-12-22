import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:pokedex_app/src/features/pokemon/flow_state/favorites_use_case.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';

/// Favorites as a list, plus a quick membership check for the hearts.
class FavoritesState extends Equatable {
  const new([this.items = const []]);

  final List<PokemonSummaryModel> items;

  Set<int> get ids => {for (final p in items) p.id};

  bool contains(int id) => items.any((p) => p.id == id);

  @override
  List<Object?> get props => [items];
}

@lazySingleton
class FavoritesCubit extends Cubit<FavoritesState> {
  new(this._useCase) : super(const FavoritesState()) {
    _subscription = _useCase.watch().listen((items) {
      if (!isClosed) emit(FavoritesState(items));
    });
  }

  final FavoritesUseCase _useCase;
  late final StreamSubscription<List<PokemonSummaryModel>> _subscription;

  Future<void> toggle(PokemonSummaryModel pokemon) => _useCase.toggle(pokemon);

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
