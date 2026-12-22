import 'package:equatable/equatable.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';

class PokemonPageModel extends Equatable {
  const new({required this.items, required this.hasMore, this.totalCount});

  /// Parses the list endpoint: `{count, next, results}`.
  factory fromApi(Map<String, dynamic> json) {
    return PokemonPageModel(
      items: [
        for (final item in json['results'] as List<dynamic>)
          PokemonSummaryModel.fromApi(item as Map<String, dynamic>),
      ],
      hasMore: json['next'] != null,
      totalCount: json['count'] as int,
    );
  }

  final List<PokemonSummaryModel> items;
  final bool hasMore;
  final int? totalCount;

  @override
  List<Object?> get props => [items, hasMore, totalCount];
}
