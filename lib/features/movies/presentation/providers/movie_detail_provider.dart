import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/movie_remote_datasource.dart';
import '../../../../shared/models/movie_model.dart';
import '../../../../shared/models/review_model.dart';

final movieDetailProvider = StateNotifierProvider.family<MovieDetailNotifier, MovieDetailState, String>(
  (ref, movieId) {
    final dataSource = ref.read(movieRemoteDataSourceProvider);
    return MovieDetailNotifier(dataSource: dataSource, movieId: movieId);
  },
);

class MovieDetailState {
  final MovieModel? movie;
  final List<MovieModel> similarMovies;
  final List<ReviewModel> reviews;
  final bool isLoading;
  final String? error;
  final bool isInWatchlist;
  final bool isInWatched;
  final bool isInLiked;

  const MovieDetailState({
    this.movie,
    this.similarMovies = const [],
    this.reviews = const [],
    this.isLoading = false,
    this.error,
    this.isInWatchlist = false,
    this.isInWatched = false,
    this.isInLiked = false,
  });

  MovieDetailState copyWith({
    MovieModel? movie,
    List<MovieModel>? similarMovies,
    List<ReviewModel>? reviews,
    bool? isLoading,
    String? error,
    bool? isInWatchlist,
    bool? isInWatched,
    bool? isInLiked,
  }) {
    return MovieDetailState(
      movie: movie ?? this.movie,
      similarMovies: similarMovies ?? this.similarMovies,
      reviews: reviews ?? this.reviews,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isInWatchlist: isInWatchlist ?? this.isInWatchlist,
      isInWatched: isInWatched ?? this.isInWatched,
      isInLiked: isInLiked ?? this.isInLiked,
    );
  }
}

class MovieDetailNotifier extends StateNotifier<MovieDetailState> {
  final MovieRemoteDataSource _dataSource;
  final String movieId;

  MovieDetailNotifier({
    required MovieRemoteDataSource dataSource,
    required this.movieId,
  })  : _dataSource = dataSource,
        super(const MovieDetailState());

  Future<void> loadMovieDetail() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _dataSource.getMovieDetail(movieId),
        _dataSource.getSimilarMovies(movieId),
        _dataSource.getMovieReviews(movieId),
      ]);

      state = state.copyWith(
        movie: MovieModel.fromJson(results[0] as Map<String, dynamic>),
        similarMovies: (results[1] as List<dynamic>)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        reviews: (results[2] as List<dynamic>)
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleWatchlist() async {
    // Implementation depends on user's system list IDs
    state = state.copyWith(isInWatchlist: !state.isInWatchlist);
  }

  Future<void> toggleWatched() async {
    state = state.copyWith(isInWatched: !state.isInWatched);
  }

  Future<void> toggleLiked() async {
    state = state.copyWith(isInLiked: !state.isInLiked);
  }
}
