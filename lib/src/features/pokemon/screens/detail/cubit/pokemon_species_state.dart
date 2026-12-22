import 'package:equatable/equatable.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_species_model.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

sealed class PokemonSpeciesState extends Equatable {
  const new();

  const factory loading() = PokemonSpeciesLoading;

  const factory failure(Failure failure) = PokemonSpeciesFailure;

  @override
  List<Object?> get props => [];
}

final class PokemonSpeciesLoading extends PokemonSpeciesState {
  const new();
}

final class PokemonSpeciesSuccess extends PokemonSpeciesState {
  const new({required this.species, this.isFromCache = false});

  final PokemonSpeciesModel species;
  final bool isFromCache;

  @override
  List<Object?> get props => [species, isFromCache];
}

final class PokemonSpeciesFailure extends PokemonSpeciesState {
  const new(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
