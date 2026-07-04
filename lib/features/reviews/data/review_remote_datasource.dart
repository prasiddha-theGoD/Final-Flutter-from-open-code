import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/api_constants.dart';

final reviewRemoteDataSourceProvider = Provider<ReviewRemoteDataSource>((ref) {
  final dioClient = ref.read(dioClientProvider);
  return ReviewRemoteDataSource(dioClient);
});

class ReviewRemoteDataSource {
  final DioClient _dioClient;

  ReviewRemoteDataSource(this._dioClient);

  Future<Map<String, dynamic>> createReview({
    required String movieId,
    required double rating,
    String? body,
    bool containsSpoiler = false,
  }) async {
    final response = await _dioClient.dio.post(
      '/reviews',
      data: {
        'movieId': movieId,
        'rating': rating,
        'body': body,
        'containsSpoiler': containsSpoiler,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getReview(String id) async {
    final response = await _dioClient.dio.get(ApiEndpoints.reviewById(id));
    return response.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateReview({
    required String id,
    double? rating,
    String? body,
    bool? containsSpoiler,
  }) async {
    final response = await _dioClient.dio.put(
      ApiEndpoints.reviewById(id),
      data: {
        if (rating != null) 'rating': rating,
        if (body != null) 'body': body,
        if (containsSpoiler != null) 'containsSpoiler': containsSpoiler,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteReview(String id) async {
    await _dioClient.dio.delete(ApiEndpoints.reviewById(id));
  }

  Future<void> toggleLike(String reviewId) async {
    await _dioClient.dio.post(ApiEndpoints.reviewLikes(reviewId));
  }

  Future<List<dynamic>> getComments(String reviewId) async {
    final response = await _dioClient.dio.get(ApiEndpoints.reviewCommentsGet(reviewId));
    return response.data as List<dynamic>;
  }

  Future<Map<String, dynamic>> addComment({
    required String reviewId,
    required String body,
    String? parentCommentId,
  }) async {
    final response = await _dioClient.dio.post(
      ApiEndpoints.reviewCommentsGet(reviewId),
      data: {
        'body': body,
        if (parentCommentId != null) 'parentCommentId': parentCommentId,
      },
    );
    return response.data as Map<String, dynamic>;
  }

  Future<void> deleteComment(String reviewId, String commentId) async {
    await _dioClient.dio.delete(ApiEndpoints.reviewCommentDelete(reviewId, commentId));
  }
}
