import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final adminRemoteDataSourceProvider = Provider<AdminRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return AdminRemoteDataSource(dioClient);
});

class AdminRemoteDataSource {
  final DioClient _dioClient;

  AdminRemoteDataSource(this._dioClient);

  Future<Map<String, dynamic>> getStats() async {
    final response = await _dioClient.dio.get(ApiEndpoints.adminStats);
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getUsers() async {
    final response = await _dioClient.dio.get(ApiEndpoints.adminUsers);
    return response.data as List<dynamic>;
  }

  Future<void> updateUserRole(String userId, String role) async {
    await _dioClient.dio.put(ApiEndpoints.adminUserRole(userId), data: {'role': role});
  }

  Future<void> banUser(String userId) async {
    await _dioClient.dio.delete(ApiEndpoints.adminUserBan(userId));
  }

  Future<void> unbanUser(String userId) async {
    await _dioClient.dio.put(ApiEndpoints.adminUserUnban(userId));
  }

  Future<List<dynamic>> getReviews() async {
    final response = await _dioClient.dio.get(ApiEndpoints.adminReviews);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getFlaggedReviews() async {
    final response = await _dioClient.dio.get(ApiEndpoints.adminFlaggedReviews);
    return response.data as List<dynamic>;
  }

  Future<void> deleteReview(String reviewId) async {
    await _dioClient.dio.delete(ApiEndpoints.adminReviewDelete(reviewId));
  }

  Future<Map<String, dynamic>> createMovie(Map<String, dynamic> movieData) async {
    final response = await _dioClient.dio.post(ApiEndpoints.adminMovies, data: movieData);
    return response.data as Map<String, dynamic>;
  }
}
