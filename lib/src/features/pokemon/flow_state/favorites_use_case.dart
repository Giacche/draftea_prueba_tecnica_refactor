import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';

/// Pokémon the user marked. Always local, so it works offline.
abstract class FavoritesUseCase {
  /// Most recently added first.
  Stream<List<PokemonSummaryModel>> watch();

  Future<void> toggle(PokemonSummaryModel pokemon);
}
