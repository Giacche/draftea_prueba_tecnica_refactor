// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon_species_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PokemonSpeciesModel _$PokemonSpeciesModelFromJson(Map<String, dynamic> json) =>
    PokemonSpeciesModel(
      descriptions: Map<String, String>.from(json['descriptions'] as Map),
      genera: Map<String, String>.from(json['genera'] as Map),
      isLegendary: json['is_legendary'] as bool,
      isMythical: json['is_mythical'] as bool,
      habitat: json['habitat'] as String?,
      evolutionChain: json['evolution_chain'] == null
          ? null
          : EvolutionNodeModel.fromJson(
              json['evolution_chain'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$PokemonSpeciesModelToJson(
  PokemonSpeciesModel instance,
) => <String, dynamic>{
  'descriptions': instance.descriptions,
  'genera': instance.genera,
  'is_legendary': instance.isLegendary,
  'is_mythical': instance.isMythical,
  'habitat': instance.habitat,
  'evolution_chain': instance.evolutionChain?.toJson(),
};
