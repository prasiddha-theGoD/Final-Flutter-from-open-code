import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/home_remote_datasource.dart';
import '../../../../shared/models/movie_model.dart';
import '../../../../shared/models/review_model.dart';

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  final dataSource = ref.read(homeRemoteDataSourceProvider);
  return HomeNotifier(dataSource: dataSource);
});

class HomeState {
  final List<MovieModel> popularMovies;
  final List<MovieModel> newReleases;
  final List<MovieModel> topRatedMovies;
  final List<MovieModel> nepaliTrending;
  final List<MovieModel> recommendedMovies;
  final List<ReviewModel> justReviewed;
  final bool isLoading;
  final String? error;

  const HomeState({
    this.popularMovies = const [],
    this.newReleases = const [],
    this.topRatedMovies = const [],
    this.nepaliTrending = const [],
    this.recommendedMovies = const [],
    this.justReviewed = const [],
    this.isLoading = false,
    this.error,
  });

  HomeState copyWith({
    List<MovieModel>? popularMovies,
    List<MovieModel>? newReleases,
    List<MovieModel>? topRatedMovies,
    List<MovieModel>? nepaliTrending,
    List<MovieModel>? recommendedMovies,
    List<ReviewModel>? justReviewed,
    bool? isLoading,
    String? error,
  }) {
    return HomeState(
      popularMovies: popularMovies ?? this.popularMovies,
      newReleases: newReleases ?? this.newReleases,
      topRatedMovies: topRatedMovies ?? this.topRatedMovies,
      nepaliTrending: nepaliTrending ?? this.nepaliTrending,
      recommendedMovies: recommendedMovies ?? this.recommendedMovies,
      justReviewed: justReviewed ?? this.justReviewed,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final HomeRemoteDataSource _dataSource;

  HomeNotifier({required HomeRemoteDataSource dataSource})
      : _dataSource = dataSource,
        super(const HomeState());

  Future<void> loadHomeData() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _dataSource.getPopularMovies(),
        _dataSource.getNewReleases(),
        _dataSource.getTopRatedMovies(),
        _dataSource.getNepaliTrending(),
        _dataSource.getRecommendedMovies().catchError((_) => <dynamic>[]),
        _dataSource.getJustReviewed().catchError((_) => <dynamic>[]),
      ]);

      state = state.copyWith(
        popularMovies: (results[0] as List<dynamic>)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        newReleases: (results[1] as List<dynamic>)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        topRatedMovies: (results[2] as List<dynamic>)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        nepaliTrending: (results[3] as List<dynamic>)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        recommendedMovies: (results[4] as List<dynamic>)
            .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        justReviewed: (results[5] as List<dynamic>)
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}
