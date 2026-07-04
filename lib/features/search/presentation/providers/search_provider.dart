import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/search_remote_datasource.dart';
import '../../../../shared/models/movie_model.dart';
import '../../../../core/utils/constants.dart';

final searchProvider = StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  final dataSource = ref.read(searchRemoteDataSourceProvider);
  return SearchNotifier(dataSource: dataSource);
});

class SearchState {
  final List<MovieModel> results;
  final bool isLoading;
  final String? query;
  final String? error;
  final bool hasMore;

  const SearchState({
    this.results = const [],
    this.isLoading = false,
    this.query,
    this.error,
    this.hasMore = true,
  });

  SearchState copyWith({
    List<MovieModel>? results,
    bool? isLoading,
    String? query,
    String? error,
    bool? hasMore,
  }) {
    return SearchState(
      results: results ?? this.results,
      isLoading: isLoading ?? this.isLoading,
      query: query ?? this.query,
      error: error,
      hasMore: hasMore ?? this.hasMore,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final SearchRemoteDataSource _dataSource;
  Timer? _debounce;

  SearchNotifier({required SearchRemoteDataSource dataSource})
      : _dataSource = dataSource,
        super(const SearchState());

  void search(String query) {
    _debounce?.cancel();
    if (query.isEmpty) {
      state = const SearchState();
      return;
    }

    state = state.copyWith(query: query, isLoading: true, error: null);

    _debounce = Timer(
      Duration(milliseconds: AppConstants.debounceMilliseconds),
      () => _performSearch(query),
    );
  }

  Future<void> _performSearch(String query, {int page = 1}) async {
    try {
      final results = await _dataSource.searchMovies(query, page: page);
      final movies = results
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (page == 1) {
        state = state.copyWith(
          results: movies,
          isLoading: false,
          hasMore: movies.length >= AppConstants.pageSize,
        );
      } else {
        state = state.copyWith(
          results: [...state.results, ...movies],
          isLoading: false,
          hasMore: movies.length >= AppConstants.pageSize,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void loadMore() {
    if (!state.hasMore || state.isLoading) return;
    final currentPage = (state.results.length / AppConstants.pageSize).ceil() + 1;
    _performSearch(state.query!, page: currentPage);
  }

  void clear() {
    _debounce?.cancel();
    state = const SearchState();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
