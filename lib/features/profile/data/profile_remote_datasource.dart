import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return ProfileRemoteDataSource(dioClient);
});

class ProfileRemoteDataSource {
  final DioClient _dioClient;

  ProfileRemoteDataSource(this._dioClient);

  Future<Map<String, dynamic>> getUserProfile(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userByUsername(username));
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getUserStats(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userStatsByUsername(username));
    return response.data as Map<String, dynamic>;
  }

  Future<List<dynamic>> getUserDiary(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userDiaryByUsername(username));
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getUserReviews(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userReviewsByUsername(username));
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getUserLists(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userListsByUsername(username));
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile({
    String? bio,
    String? avatarUrl,
  }) async {
    final response = await _dioClient.dio.put(
      ApiEndpoints.updateProfile,
      data: {
        if (bio != null) 'bio': bio,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> followUser(String username) async {
    await _dioClient.dio.post(ApiEndpoints.userFollowByUsername(username));
  }

  Future<List<dynamic>> getFollowers(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userFollowersByUsername(username));
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getFollowing(String username) async {
    final response = await _dioClient.dio.get(ApiEndpoints.userFollowingByUsername(username));
    return response.data as List<dynamic>;
  }
}
