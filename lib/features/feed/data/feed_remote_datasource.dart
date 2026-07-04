import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final feedRemoteDataSourceProvider = Provider<FeedRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return FeedRemoteDataSource(dioClient);
});

class FeedRemoteDataSource {
  final DioClient _dioClient;

  FeedRemoteDataSource(this._dioClient);

  Future<List<dynamic>> getActivityFeed() async {
    final response = await _dioClient.dio.get(ApiEndpoints.feedActivity);
    return response.data as List<dynamic>;
  }

  Future<List<dynamic>> getUserActivity(String username) async {
    final response = await _dioClient.dio.get(
      '${ApiEndpoints.userByUsername(username)}/activity',
    );
    return response.data as List<dynamic>;
  }
}
