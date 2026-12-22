import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:pokedex_app/src/features/pokemon/utils/pokemon_url.dart';

part 'evolution_node_model.g.dart';

/// Where a Pokémon sits in an evolution line, and what triggers the step.
@JsonSerializable(explicitToJson: true)
class EvolutionNodeModel extends Equatable {
  const new({
    required this.id,
    required this.name,
    this.minLevel,
    this.item,
    this.children = const [],
  });

  factory fromJson(Map<String, dynamic> json) =>
      _$EvolutionNodeModelFromJson(json);

  /// Parses a link of `/evolution-chain/{id}` (`chain` and each `evolves_to`).
  factory fromApi(Map<String, dynamic> link) {
    final species = link['species'] as Map<String, dynamic>;
    final details = link['evolution_details'] as List<dynamic>? ?? const [];
    final detail = details.isEmpty
        ? null
        : details.first as Map<String, dynamic>;
    final item = detail?['item'] as Map<String, dynamic>?;
    return EvolutionNodeModel(
      id: pokemonIdFromUrl(species['url'] as String),
      name: species['name'] as String,
      minLevel: detail?['min_level'] as int?,
      item: item?['name'] as String?,
      children: [
        for (final next in link['evolves_to'] as List<dynamic>? ?? const [])
          EvolutionNodeModel.fromApi(next as Map<String, dynamic>),
      ],
    );
  }

  final int id;
  final String name;

  /// Level needed to evolve into this node, when the trigger is a level up.
  final int? minLevel;

  /// Item used to evolve into this node (stones, trades with items, ...).
  final String? item;
  final List<EvolutionNodeModel> children;

  bool get hasEvolutions => children.isNotEmpty;

  String get imageUrl => spriteUrlFor(id);

  Map<String, dynamic> toJson() => _$EvolutionNodeModelToJson(this);

  @override
  List<Object?> get props => [id, name, minLevel, item, children];
}
