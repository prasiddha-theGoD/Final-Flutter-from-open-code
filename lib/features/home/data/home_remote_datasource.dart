import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return HomeRemoteDataSource(dioClient);
});

class HomeRemoteDataSource {
  final DioClient _dioClient;

  HomeRemoteDataSource(this._dioClient);

  Future<List<dynamic>> getPopularMovies() async {
    final response = await _dioClient.dio.get(ApiEndpoints.popular);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getNewReleases() async {
    final response = await _dioClient.dio.get(ApiEndpoints.newReleases);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getTopRatedMovies() async {
    final response = await _dioClient.dio.get(ApiEndpoints.topRated);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getNepaliTrending() async {
    final response = await _dioClient.dio.get(ApiEndpoints.nepaliTrending);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getRecommendedMovies() async {
    final response = await _dioClient.dio.get(ApiEndpoints.recommended);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getJustReviewed() async {
    final response = await _dioClient.dio.get('/reviews/recent');
    return response.data as List<dynamic>;
  }
}
