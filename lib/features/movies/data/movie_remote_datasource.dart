import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final movieRemoteDataSourceProvider = Provider<MovieRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return MovieRemoteDataSource(dioClient);
});

class MovieRemoteDataSource {
  final DioClient _dioClient;

  MovieRemoteDataSource(this._dioClient);

  Future<Map<String, dynamic>> getMovieDetail(String id) async {
    final response = await _dioClient.dio.get(ApiEndpoints.movieById(id));
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getSimilarMovies(String id) async {
    final response = await _dioClient.dio.get(ApiEndpoints.similarMoviesById(id));
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getMovieReviews(String id) async {
    final response = await _dioClient.dio.get(ApiEndpoints.movieReviewsById(id));
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getPersonDetail(String id) async {
    final response = await _dioClient.dio.get(ApiEndpoints.personById(id));
    return response.data as List<dynamic>;
  }

  Future<void> toggleMovieToList({
    required String listId,
    required String movieId,
  }) async {
    try {
      await _dioClient.dio.post(
        ApiEndpoints.listMovies(listId),
        data: {'movieId': movieId},
      );
    } catch (_) {
      await _dioClient.dio.delete(
        ApiEndpoints.listMovieItem(listId, movieId),
      );
    }
  }
}
