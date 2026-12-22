import 'package:equatable/equatable.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_detail_model.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

sealed class PokemonDetailState extends Equatable {
  const new();

  const factory loading() = PokemonDetailLoading;

  const factory failure(Failure failure) = PokemonDetailFailure;

  @override
  List<Object?> get props => [];
}

final class PokemonDetailLoading extends PokemonDetailState {
  const new();
}

final class PokemonDetailSuccess extends PokemonDetailState {
  const new({required this.detail, this.isFromCache = false});

  final PokemonDetailModel detail;
  final bool isFromCache;

  @override
  List<Object?> get props => [detail, isFromCache];
}

final class PokemonDetailFailure extends PokemonDetailState {
  const new(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
