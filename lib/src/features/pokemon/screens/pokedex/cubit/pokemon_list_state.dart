import 'package:equatable/equatable.dart';
import 'package:pokedex_app/src/features/pokemon/models/pokemon_summary_model.dart';
import 'package:pokedex_app/src/shared/error/failures.dart';

enum PokemonListStatus { initial, loading, success, failure }

const _keep = Object();

class PokemonListState extends Equatable {
  const new({
    this.status = PokemonListStatus.initial,
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.isFromCache = false,
    this.failure,
    this.loadMoreFailure,
    this.refreshFailure,
  });

  final PokemonListStatus status;
  final List<PokemonSummaryModel> items;
  final bool hasMore;
  final bool isLoadingMore;

  /// True while the first page is requested again (pull to refresh or the
  /// offline banner retry). The previous items are kept in the state.
  final bool isRefreshing;

  /// True when the last page came from the local cache (offline).
  final bool isFromCache;

  /// Set when the first page failed and there is nothing to show.
  final Failure? failure;

  /// Set when a later page failed; items are preserved and the footer
  /// offers to request that same page again.
  final Failure? loadMoreFailure;

  /// Set when refreshing the first page failed; items are preserved and a
  /// notice offers to refresh again.
  final Failure? refreshFailure;

  /// Passing `null` to a failure clears it; omitting it keeps the current one.
  PokemonListState copyWith({
    PokemonListStatus? status,
    List<PokemonSummaryModel>? items,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    bool? isFromCache,
    Object? failure = _keep,
    Object? loadMoreFailure = _keep,
    Object? refreshFailure = _keep,
  }) {
    return PokemonListState(
      status: status ?? this.status,
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isFromCache: isFromCache ?? this.isFromCache,
      failure: identical(failure, _keep) ? this.failure : failure as Failure?,
      loadMoreFailure: identical(loadMoreFailure, _keep)
          ? this.loadMoreFailure
          : loadMoreFailure as Failure?,
      refreshFailure: identical(refreshFailure, _keep)
          ? this.refreshFailure
          : refreshFailure as Failure?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    hasMore,
    isLoadingMore,
    isRefreshing,
    isFromCache,
    failure,
    loadMoreFailure,
    refreshFailure,
  ];
}
