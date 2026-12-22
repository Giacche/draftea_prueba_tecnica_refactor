import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_detail_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/models/pokemon_page_model.dart';
import 'package:pokedex_app/src/features/pokemon/utils/pokemon_url.dart';

import '../../../../helpers/pokemon_mocks.dart';

void main() {
  group('pokemonIdFromUrl', () {
    test('extracts the id with trailing slash', () {
      expect(pokemonIdFromUrl('https://pokeapi.co/api/v2/pokemon/25/'), 25);
    });

    test('extracts the id without trailing slash', () {
      expect(pokemonIdFromUrl('https://pokeapi.co/api/v2/pokemon/7'), 7);
    });

    test('throws FormatException for a non numeric id', () {
      expect(
        () => pokemonIdFromUrl('https://pokeapi.co/api/v2/pokemon/abc/'),
        throwsFormatException,
      );
    });
  });

  group('PokemonPageModel', () {
    test('parses the list building the sprite url', () {
      final page = PokemonPageModel.fromApi(listJson);

      expect(page.totalCount, 1302);
      expect(page.hasMore, isTrue);
      expect(page.items.first.id, 1);
      expect(page.items.first.name, 'bulbasaur');
      expect(page.items.first.imageUrl, spriteUrlFor(1));
    });

    test('has no more pages when next is null', () {
      final json = Map<String, dynamic>.of(listJson)..['next'] = null;
      final page = PokemonPageModel.fromApi(json);

      expect(page.hasMore, isFalse);
    });
  });

  group('PokemonSummaryModel', () {
    test('round trips through json', () {
      final summary = PokemonSummaryModel.fromJson(pikachuSummary.toJson());

      expect(summary, pikachuSummary);
    });
  });

  group('PokemonDetailModel', () {
    test('maps every field and prefers the official artwork', () {
      final detail = PokemonDetailModel.fromApi(detailJson);

      expect(detail.id, 25);
      expect(detail.imageUrl, 'https://img.test/art.png');
      expect(detail.heightMeters, 0.4);
      expect(detail.weightKg, 6);
      expect(detail.types, ['electric']);
      expect(detail.stats.single.name, 'hp');
      expect(detail.stats.single.value, 35);
      expect(detail.abilities, ['static']);
    });

    test('falls back to front_default and then to the built url', () {
      final noArtwork = {
        ...detailJson,
        'sprites': {'front_default': 'https://img.test/front.png'},
      };
      expect(
        PokemonDetailModel.fromApi(noArtwork).imageUrl,
        'https://img.test/front.png',
      );

      final noSprites = {...detailJson, 'sprites': <String, dynamic>{}};
      expect(PokemonDetailModel.fromApi(noSprites).imageUrl, spriteUrlFor(25));
    });

    test('builds the favorite thumbnail from its id', () {
      expect(pikachuDetail.summary.id, 25);
      expect(pikachuDetail.summary.imageUrl, spriteUrlFor(25));
    });

    test('round trips through json', () {
      final detail = PokemonDetailModel.fromApi(detailJson);

      expect(PokemonDetailModel.fromJson(detail.toJson()), detail);
    });
  });
}
