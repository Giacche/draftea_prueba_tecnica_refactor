// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evolution_node_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EvolutionNodeModel _$EvolutionNodeModelFromJson(Map<String, dynamic> json) =>
    EvolutionNodeModel(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      minLevel: (json['min_level'] as num?)?.toInt(),
      item: json['item'] as String?,
      children:
          (json['children'] as List<dynamic>?)
              ?.map(
                (e) => EvolutionNodeModel.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

Map<String, dynamic> _$EvolutionNodeModelToJson(EvolutionNodeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'min_level': instance.minLevel,
      'item': instance.item,
      'children': instance.children.map((e) => e.toJson()).toList(),
    };
