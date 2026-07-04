import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final listRemoteDataSourceProvider = Provider<ListRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return ListRemoteDataSource(dioClient);
});

class ListRemoteDataSource {
  final DioClient _dioClient;

  ListRemoteDataSource(this._dioClient);

  Future<List<dynamic>> getUserLists() async {
    final response = await _dioClient.dio.get(ApiEndpoints.lists);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getUserListsByUsername(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userListsByUsername(username));
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> getListDetail(String id) async {
    final response = await _dioClient.dio.get(ApiEndpoints.listById(id));
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createList({
    required String name,
    String? description,
    bool isPrivate = false,
  }) async {
    final response = await _dioClient.dio.post(
      ApiEndpoints.lists,
      data: {
        'name': name,
        'description': description,
        'isPrivate': isPrivate,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateList({
    required String id,
    String? name,
    String? description,
    bool? isPrivate,
  }) async {
    final response = await _dioClient.dio.put(
      ApiEndpoints.listById(id),
      data: {
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (isPrivate != null) 'isPrivate': isPrivate,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteList(String id) async {
    await _dioClient.dio.delete(ApiEndpoints.listById(id));
  }

  Future<void> addMovieToList(String listId, String movieId) async {
    await _dioClient.dio.post(
      ApiEndpoints.listMovies(listId),
      data: {'movieId': movieId},
    );
  }

  Future<void> removeMovieFromList(String listId, String movieId) async {
    await _dioClient.dio.delete(ApiEndpoints.listMovieItem(listId, movieId));
  }
}
