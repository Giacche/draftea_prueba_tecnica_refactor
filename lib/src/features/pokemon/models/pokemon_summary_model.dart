import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokedex_app/src/features/pokemon/utils/pokemon_url.dart';

part 'pokemon_summary_model.g.dart';

@JsonSerializable(explicitToJson: true)
class PokemonSummaryModel extends Equatable {
  const new({required this.id, required this.name, required this.imageUrl});

  factory fromJson(Map<String, dynamic> json) =>
      _$PokemonSummaryModelFromJson(json);

  /// Parses one entry of the list endpoint: `{name, url}`.
  factory fromApi(Map<String, dynamic> json) {
    final id = pokemonIdFromUrl(json['url'] as String);
    return PokemonSummaryModel(
      id: id,
      name: json['name'] as String,
      imageUrl: spriteUrlFor(id),
    );
  }

  final int id;
  final String name;
  final String imageUrl;

  Map<String, dynamic> toJson() => _$PokemonSummaryModelToJson(this);

  @override
  List<Object?> get props => [id, name, imageUrl];
}
