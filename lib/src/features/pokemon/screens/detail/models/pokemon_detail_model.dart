import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/features/pokemon/screens/detail/models/pokemon_stat_model.dart';
import 'package:pokedex_app/src/features/pokemon/utils/pokemon_url.dart';

part 'pokemon_detail_model.g.dart';

@JsonSerializable(explicitToJson: true)
class PokemonDetailModel extends Equatable {
  const new({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.heightDm,
    required this.weightHg,
    required this.types,
    required this.stats,
    required this.abilities,
  });

  factory fromJson(Map<String, dynamic> json) =>
      _$PokemonDetailModelFromJson(json);

  /// Parses `/pokemon/{id}`, flattening the nested slots.
  factory fromApi(Map<String, dynamic> json) {
    final id = json['id'] as int;
    final sprites = json['sprites'] as Map<String, dynamic>;
    final other = sprites['other'] as Map<String, dynamic>?;
    final artwork = other?['official-artwork'] as Map<String, dynamic>?;
    return PokemonDetailModel(
      id: id,
      name: json['name'] as String,
      imageUrl:
          artwork?['front_default'] as String? ??
          sprites['front_default'] as String? ??
          spriteUrlFor(id),
      heightDm: json['height'] as int,
      weightHg: json['weight'] as int,
      types: [
        for (final slot in json['types'] as List<dynamic>)
          _nameOf(slot as Map<String, dynamic>, 'type'),
      ],
      stats: [
        for (final slot in json['stats'] as List<dynamic>)
          PokemonStatModel(
            name: _nameOf(slot as Map<String, dynamic>, 'stat'),
            value: slot['base_stat'] as int,
          ),
      ],
      abilities: [
        for (final slot in json['abilities'] as List<dynamic>)
          _nameOf(slot as Map<String, dynamic>, 'ability'),
      ],
    );
  }

  final int id;
  final String name;
  final String imageUrl;

  /// Decimetres, as returned by the API.
  final int heightDm;

  /// Hectograms, as returned by the API.
  final int weightHg;
  final List<String> types;
  final List<PokemonStatModel> stats;
  final List<String> abilities;

  /// Thumbnail form, used to save the Pokémon as a favorite.
  PokemonSummaryModel get summary =>
      PokemonSummaryModel(id: id, name: name, imageUrl: spriteUrlFor(id));

  double get heightMeters => heightDm / 10;
  double get weightKg => weightHg / 10;

  Map<String, dynamic> toJson() => _$PokemonDetailModelToJson(this);

  @override
  List<Object?> get props => [
    id,
    name,
    imageUrl,
    heightDm,
    weightHg,
    types,
    stats,
    abilities,
  ];
}

String _nameOf(Map<String, dynamic> slot, String key) =>
    (slot[key] as Map<String, dynamic>)['name'] as String;
