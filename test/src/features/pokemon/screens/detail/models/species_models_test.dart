import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/evolution_node_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_species_model.dart';

import '../../../../../../helpers/pokemon_mocks.dart';

void main() {
  final species = PokemonSpeciesModel.fromApi(speciesJson);
  final chain = EvolutionNodeModel.fromApi(
    evolutionChainJson['chain']! as Map<String, dynamic>,
  );

  group('species', () {
    test('keeps en/es text, cleans line breaks and keeps the latest entry', () {
      expect(species.descriptions, {
        'en': 'When several of these gather.',
        'es': 'Cuando se juntan varios.',
      });
      expect(species.genera, {'en': 'Mouse Pokémon', 'es': 'Pokémon Ratón'});
      expect(species.isMythical, isTrue);
      expect(species.habitat, 'forest');
    });

    test('falls back to english for other languages', () {
      expect(species.description('fr'), 'When several of these gather.');
      expect(species.genus('es'), 'Pokémon Ratón');
    });

    test('parses the evolution chain id from the url', () {
      expect(PokemonSpeciesModel.evolutionChainIdOf(speciesJson), 10);
    });

    test('round trips through json with its chain', () {
      final withChain = species.withChain(chain);

      expect(PokemonSpeciesModel.fromJson(withChain.toJson()), withChain);
    });
  });

  group('evolution chain', () {
    test('builds the tree with triggers', () {
      expect(chain.name, 'pichu');
      final pikachu = chain.children.single;
      expect(pikachu.id, 25);
      expect(pikachu.minLevel, isNull);
      final raichu = pikachu.children.single;
      expect(raichu.item, 'thunder-stone');
      expect(raichu.hasEvolutions, isFalse);
    });
  });
}
