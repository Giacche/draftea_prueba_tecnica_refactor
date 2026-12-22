import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_detail_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_species_model.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

abstract class DetailUseCase {
  Future<Result<Fetched<PokemonDetailModel>>> getDetail(int id);

  /// Species text, classification and evolution line, with the chain
  /// already resolved.
  Future<Result<Fetched<PokemonSpeciesModel>>> getSpecies(int id);
}
