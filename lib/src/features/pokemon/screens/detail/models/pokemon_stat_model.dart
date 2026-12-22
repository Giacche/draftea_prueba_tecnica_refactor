import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'pokemon_stat_model.g.dart';

@JsonSerializable(explicitToJson: true)
class PokemonStatModel extends Equatable {
  const new({required this.name, required this.value});

  factory fromJson(Map<String, dynamic> json) =>
      _$PokemonStatModelFromJson(json);

  final String name;
  final int value;

  Map<String, dynamic> toJson() => _$PokemonStatModelToJson(this);

  @override
  List<Object?> get props => [name, value];
}
