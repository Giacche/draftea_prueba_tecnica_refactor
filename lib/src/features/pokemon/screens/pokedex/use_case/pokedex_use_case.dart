import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/models/pokemon_page_model.dart';
import 'package:pokedex_app/src/shared/error/result.dart';
import 'package:pokedex_app/src/shared/models/fetched.dart';

abstract class PokedexUseCase {
  Future<Result<Fetched<PokemonPageModel>>> getPage({
    required int offset,
    required int limit,
  });

  /// Every Pokémon stored on the device so far; never touches the network.
  Future<Result<List<PokemonSummaryModel>>> getDownloaded();

  /// Ids of the Pokémon that have [type].
  Future<Result<Fetched<Set<int>>>> getIdsByType(String type);
}
