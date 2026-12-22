import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/evolution_node_model.dart';

part 'pokemon_species_model.g.dart';

/// Languages kept from the API: the app ships `en` and `es`, and storing every
/// translation would bloat the cache for nothing.
const supportedLanguages = {'en', 'es'};

/// Species-level data: text, classification and the evolution line.
@JsonSerializable(explicitToJson: true)
class PokemonSpeciesModel extends Equatable {
  const new({
    required this.descriptions,
    required this.genera,
    required this.isLegendary,
    required this.isMythical,
    this.habitat,
    this.evolutionChain,
  });

  factory fromJson(Map<String, dynamic> json) =>
      _$PokemonSpeciesModelFromJson(json);

  /// Parses `/pokemon-species/{id}`. The chain is attached by the repository
  /// once it has been fetched.
  factory fromApi(Map<String, dynamic> json, {EvolutionNodeModel? chain}) {
    final descriptions = <String, String>{};
    for (final entry in json['flavor_text_entries'] as List<dynamic>? ?? []) {
      final map = entry as Map<String, dynamic>;
      final lang = (map['language'] as Map<String, dynamic>)['name'] as String;
      if (!supportedLanguages.contains(lang)) continue;
      // Entries are ordered oldest to newest: keep the latest per language.
      descriptions[lang] = _clean(map['flavor_text'] as String);
    }
    final genera = <String, String>{};
    for (final entry in json['genera'] as List<dynamic>? ?? []) {
      final map = entry as Map<String, dynamic>;
      final lang = (map['language'] as Map<String, dynamic>)['name'] as String;
      if (supportedLanguages.contains(lang)) {
        genera[lang] = map['genus'] as String;
      }
    }
    final habitat = json['habitat'] as Map<String, dynamic>?;
    return PokemonSpeciesModel(
      descriptions: descriptions,
      genera: genera,
      isLegendary: json['is_legendary'] as bool? ?? false,
      isMythical: json['is_mythical'] as bool? ?? false,
      habitat: habitat?['name'] as String?,
      evolutionChain: chain,
    );
  }

  /// Id of the evolution chain, parsed from `.../evolution-chain/10/`.
  static int? evolutionChainIdOf(Map<String, dynamic> json) {
    final url =
        (json['evolution_chain'] as Map<String, dynamic>?)?['url'] as String?;
    if (url == null) return null;
    final segments = Uri.parse(url).pathSegments.where((s) => s.isNotEmpty);
    return segments.isEmpty ? null : int.tryParse(segments.last);
  }

  /// Pokédex entry by language code (`en`, `es`).
  final Map<String, String> descriptions;

  /// Category by language code, e.g. `Seed Pokémon`.
  final Map<String, String> genera;
  final bool isLegendary;
  final bool isMythical;
  final String? habitat;
  final EvolutionNodeModel? evolutionChain;

  String? description(String languageCode) =>
      descriptions[languageCode] ?? descriptions['en'];

  String? genus(String languageCode) => genera[languageCode] ?? genera['en'];

  PokemonSpeciesModel withChain(EvolutionNodeModel? chain) =>
      PokemonSpeciesModel(
        descriptions: descriptions,
        genera: genera,
        isLegendary: isLegendary,
        isMythical: isMythical,
        habitat: habitat,
        evolutionChain: chain,
      );

  Map<String, dynamic> toJson() => _$PokemonSpeciesModelToJson(this);

  @override
  List<Object?> get props => [
    descriptions,
    genera,
    isLegendary,
    isMythical,
    habitat,
    evolutionChain,
  ];
}

/// Game text uses form feeds and soft line breaks for the in-game box.
String _clean(String raw) =>
    raw.replaceAll(RegExp(r'[\n\f\r]+'), ' ').replaceAll('  ', ' ').trim();
