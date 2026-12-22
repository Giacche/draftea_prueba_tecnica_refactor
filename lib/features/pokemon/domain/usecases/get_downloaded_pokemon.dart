import 'package:injectable/injectable.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_summary.dart';
import 'package:pokedex_app/features/pokemon/domain/pokemon_repository.dart';
import 'package:pokedex_app/src/shared/error/result.dart';

@injectable
class GetDownloadedPokemon {
  const new(this._repository);

  final PokemonRepository _repository;

  Future<Result<List<PokemonSummary>>> call() => _repository.getDownloaded();
}
