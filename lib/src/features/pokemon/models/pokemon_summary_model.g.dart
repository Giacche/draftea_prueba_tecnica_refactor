// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pokemon_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PokemonSummaryModel _$PokemonSummaryModelFromJson(Map<String, dynamic> json) =>
    PokemonSummaryModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      imageUrl: json['image_url'] as String,
    );

Map<String, dynamic> _$PokemonSummaryModelToJson(
  PokemonSummaryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'image_url': instance.imageUrl,
};
