import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/review_remote_datasource.dart';
import '../../../../shared/models/review_model.dart';

final reviewDetailProvider =
    StateNotifierProvider.family<ReviewDetailNotifier, ReviewDetailState, String>(
  (ref, reviewId) {
    final dataSource = ref.read(reviewRemoteDataSourceProvider);
    return ReviewDetailNotifier(dataSource: dataSource, reviewId: reviewId);
  },
);

class ReviewDetailState {
  final ReviewModel? review;
  final List<ReviewComment> comments;
  final bool isLoading;
  final bool isLiked;
  final String? error;

  const ReviewDetailState({
    this.review,
    this.comments = const [],
    this.isLoading = false,
    this.isLiked = false,
    this.error,
  });

  ReviewDetailState copyWith({
    ReviewModel? review,
    List<ReviewComment>? comments,
    bool? isLoading,
    bool? isLiked,
    String? error,
  }) {
    return ReviewDetailState(
      review: review ?? this.review,
      comments: comments ?? this.comments,
      isLoading: isLoading ?? this.isLoading,
      isLiked: isLiked ?? this.isLiked,
      error: error,
    );
  }
}

class ReviewDetailNotifier extends StateNotifier<ReviewDetailState> {
  final ReviewRemoteDataSource _dataSource;
  final String reviewId;

  ReviewDetailNotifier({
    required ReviewRemoteDataSource dataSource,
    required this.reviewId,
  })  : _dataSource = dataSource,
        super(const ReviewDetailState());

  Future<void> loadReview() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _dataSource.getReview(reviewId),
        _dataSource.getComments(reviewId),
      ]);

      state = state.copyWith(
        review: ReviewModel.fromJson(results[0] as Map<String, dynamic>),
        comments: (results[1] as List<dynamic>)
            .map((e) => ReviewComment.fromJson(e as Map<String, dynamic>))
            .toList(),
        isLiked: (results[0] as Map<String, dynamic>)['isLiked'] as bool? ?? false,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> toggleLike() async {
    try {
      await _dataSource.toggleLike(reviewId);
      state = state.copyWith(isLiked: !state.isLiked);
    } catch (_) {}
  }

  Future<void> addComment(String body) async {
    try {
      await _dataSource.addComment(reviewId: reviewId, body: body);
      await loadReview();
    } catch (_) {}
  }

  Future<void> deleteReview() async {
    try {
      await _dataSource.deleteReview(reviewId);
    } catch (_) {}
  }
}
