import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final searchRemoteDataSourceProvider = Provider<SearchRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return SearchRemoteDataSource(dioClient);
});

class SearchRemoteDataSource {
  final DioClient _dioClient;

  SearchRemoteDataSource(this._dioClient);

  Future<List<dynamic>> searchMovies(String query, {int page = 1}) async {
    final response = await _dioClient.dio.get(
      ApiEndpoints.movieSearch,
      queryParameters: {'q': query, 'page': page},
    );
    return response.data as List<dynamic>;
  }
}
