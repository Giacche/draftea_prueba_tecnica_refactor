import 'package:injectable/injectable.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/fetched.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_page.dart';
import 'package:pokedex_app/features/pokemon/domain/pokemon_repository.dart';
import 'package:pokedex_app/src/shared/error/result.dart';

@lazySingleton
class GetPokemonPage {
  const new(this._repository);

  final PokemonRepository _repository;

  Future<Result<Fetched<PokemonPage>>> call({
    required int offset,
    required int limit,
  }) => _repository.getPage(offset: offset, limit: limit);
}
