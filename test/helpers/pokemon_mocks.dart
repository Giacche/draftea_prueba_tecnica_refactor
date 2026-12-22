import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_detail_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_stat_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/pokedex/models/pokemon_page_model.dart';

const pikachuSummary = PokemonSummaryModel(
  id: 25,
  name: 'pikachu',
  imageUrl: 'https://img.test/25.png',
);

const bulbasaurSummary = PokemonSummaryModel(
  id: 1,
  name: 'bulbasaur',
  imageUrl: 'https://img.test/1.png',
);

const pikachuDetail = PokemonDetailModel(
  id: 25,
  name: 'pikachu',
  imageUrl: 'https://img.test/25.png',
  heightDm: 4,
  weightHg: 60,
  types: ['electric'],
  stats: [
    PokemonStatModel(name: 'hp', value: 35),
    PokemonStatModel(name: 'attack', value: 55),
  ],
  abilities: ['static', 'lightning-rod'],
);

List<PokemonSummaryModel> summaries(int from, int count) => [
  for (var i = 0; i < count; i++)
    PokemonSummaryModel(
      id: from + i,
      name: 'pokemon-${from + i}',
      imageUrl: 'https://img.test/${from + i}.png',
    ),
];

PokemonPageModel pageOf(
  List<PokemonSummaryModel> items, {
  bool hasMore = true,
}) => PokemonPageModel(items: items, hasMore: hasMore, totalCount: 1000);

const listJson = <String, dynamic>{
  'count': 1302,
  'next': 'https://pokeapi.co/api/v2/pokemon?offset=2&limit=2',
  'previous': null,
  'results': [
    {'name': 'bulbasaur', 'url': 'https://pokeapi.co/api/v2/pokemon/1/'},
    {'name': 'ivysaur', 'url': 'https://pokeapi.co/api/v2/pokemon/2/'},
  ],
};

const detailJson = <String, dynamic>{
  'id': 25,
  'name': 'pikachu',
  'height': 4,
  'weight': 60,
  'types': [
    {
      'slot': 1,
      'type': {'name': 'electric', 'url': 'x'},
    },
  ],
  'stats': [
    {
      'base_stat': 35,
      'effort': 0,
      'stat': {'name': 'hp', 'url': 'x'},
    },
  ],
  'abilities': [
    {
      'is_hidden': false,
      'slot': 1,
      'ability': {'name': 'static', 'url': 'x'},
    },
  ],
  'sprites': {
    'front_default': 'https://img.test/front.png',
    'other': {
      'official-artwork': {'front_default': 'https://img.test/art.png'},
    },
  },
};

const speciesJson = <String, dynamic>{
  'is_legendary': false,
  'is_mythical': true,
  'habitat': {'name': 'forest'},
  'evolution_chain': {'url': 'https://pokeapi.co/api/v2/evolution-chain/10/'},
  'flavor_text_entries': [
    {
      'flavor_text': 'Old\nentry',
      'language': {'name': 'en'},
    },
    {
      'flavor_text': 'When several\fof these gather.',
      'language': {'name': 'en'},
    },
    {
      'flavor_text': 'Cuando se juntan\nvarios.',
      'language': {'name': 'es'},
    },
    {
      'flavor_text': 'Quand plusieurs',
      'language': {'name': 'fr'},
    },
  ],
  'genera': [
    {
      'genus': 'Mouse Pokémon',
      'language': {'name': 'en'},
    },
    {
      'genus': 'Pokémon Ratón',
      'language': {'name': 'es'},
    },
    {
      'genus': 'Pokémon Souris',
      'language': {'name': 'fr'},
    },
  ],
};

const evolutionChainJson = <String, dynamic>{
  'chain': {
    'species': {
      'name': 'pichu',
      'url': 'https://pokeapi.co/api/v2/pokemon-species/172/',
    },
    'evolution_details': <dynamic>[],
    'evolves_to': [
      {
        'species': {
          'name': 'pikachu',
          'url': 'https://pokeapi.co/api/v2/pokemon-species/25/',
        },
        'evolution_details': [
          {
            'min_level': null,
            'item': null,
            'trigger': {'name': 'level-up'},
          },
        ],
        'evolves_to': [
          {
            'species': {
              'name': 'raichu',
              'url': 'https://pokeapi.co/api/v2/pokemon-species/26/',
            },
            'evolution_details': [
              {
                'min_level': null,
                'item': {'name': 'thunder-stone'},
              },
            ],
            'evolves_to': <dynamic>[],
          },
        ],
      },
    ],
  },
};

const typeJson = <String, dynamic>{
  'pokemon': [
    {
      'pokemon': {
        'name': 'pikachu',
        'url': 'https://pokeapi.co/api/v2/pokemon/25/',
      },
    },
    {
      'pokemon': {
        'name': 'pikachu-gmax',
        'url': 'https://pokeapi.co/api/v2/pokemon/10199/',
      },
    },
  ],
};

/// A list page the way the API returns it, for the window starting at [from].
Map<String, dynamic> pageJson(
  int from,
  int count, {
  int total = 100,
  bool hasNext = true,
}) => {
  'count': total,
  'next': hasNext ? 'https://pokeapi.co/api/v2/pokemon?offset=x' : null,
  'previous': null,
  'results': [
    for (var i = from; i < from + count; i++)
      {'name': 'pokemon-$i', 'url': 'https://pokeapi.co/api/v2/pokemon/$i/'},
  ],
};
