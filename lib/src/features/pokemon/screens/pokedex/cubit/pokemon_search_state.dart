import 'package:equatable/equatable.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

enum PokemonSearchStatus { idle, loading, ready, failure }

const _keep = Object();

class PokemonSearchState extends Equatable {
  const new({
    this.query = '',
    this.type,
    this.favoritesOnly = false,
    this.status = PokemonSearchStatus.idle,
    this.results = const [],
    this.isFromCache = false,
    this.failure,
  });

  final String query;
  final String? type;
  final bool favoritesOnly;
  final PokemonSearchStatus status;
  final List<PokemonSummaryModel> results;
  final bool isFromCache;
  final Failure? failure;

  /// When false the screen shows the regular paginated list.
  bool get isActive => query.trim().isNotEmpty || type != null || favoritesOnly;

  /// Passing `null` to [type] or [failure] clears it; omitting it keeps it.
  PokemonSearchState copyWith({
    String? query,
    Object? type = _keep,
    bool? favoritesOnly,
    PokemonSearchStatus? status,
    List<PokemonSummaryModel>? results,
    bool? isFromCache,
    Object? failure = _keep,
  }) {
    return PokemonSearchState(
      query: query ?? this.query,
      type: identical(type, _keep) ? this.type : type as String?,
      favoritesOnly: favoritesOnly ?? this.favoritesOnly,
      status: status ?? this.status,
      results: results ?? this.results,
      isFromCache: isFromCache ?? this.isFromCache,
      failure: identical(failure, _keep) ? this.failure : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    query,
    type,
    favoritesOnly,
    status,
    results,
    isFromCache,
    failure,
  ];
}
