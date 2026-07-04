import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/review_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../movies/presentation/widgets/star_rating.dart';

class ReviewDetailScreen extends ConsumerStatefulWidget {
  final String id;

  const ReviewDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ReviewDetailScreen> createState() => _ReviewDetailScreenState();
}

class _ReviewDetailScreenState extends ConsumerState<ReviewDetailScreen> {
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(reviewDetailProvider(widget.id).notifier).loadReview();
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewDetailProvider(widget.id));
    final notifier = ref.read(reviewDetailProvider(widget.id).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review'),
        actions: [
          if (state.review?.user?.id == 0)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => notifier.deleteReview(),
            ),
        ],
      ),
      body: state.isLoading
          ? const AppLoadingIndicator()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: notifier.loadReview,
                )
              : _buildContent(state, notifier),
    );
  }

  Widget _buildContent(ReviewDetailState state, ReviewDetailNotifier notifier) {
    final review = state.review!;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: review.user?.avatarUrl != null
                          ? NetworkImage(review.user!.avatarUrl!)
                          : null,
                      child: review.user?.avatarUrl == null
                          ? Text(review.user?.username[0].toUpperCase() ?? '?')
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(review.user?.username ?? 'Anonymous',
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                            review.createdAt.timeAgo,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    StarRatingDisplay(rating: review.rating, size: 18),
                  ],
                ),
                if (review.movie != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    review.movie!['title'] as String? ?? '',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                  ),
                ],
                const SizedBox(height: 16),
                if (review.containsSpoiler)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.tertiary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.tertiary),
                        SizedBox(width: 8),
                        Text('Contains spoilers',
                            style: TextStyle(color: AppColors.tertiary, fontSize: 13)),
                      ],
                    ),
                  ),
                if (review.body != null && review.body!.isNotEmpty)
                  Text(
                    review.body!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.7),
                  ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        state.isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                        color: state.isLiked ? AppColors.tertiary : null,
                      ),
                      onPressed: notifier.toggleLike,
                    ),
                    Text('${review.likeCount + (state.isLiked ? 1 : 0)} likes',
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 24),
                    const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                    const SizedBox(width: 4),
                    Text('${review.commentCount} comments',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Comments', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                if (state.comments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('No comments yet',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.onSurfaceVariant,
                              )),
                    ),
                  )
                else
                  ...state.comments.map((comment) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundImage: comment.user?.avatarUrl != null
                                  ? NetworkImage(comment.user!.avatarUrl!)
                                  : null,
                              child: comment.user?.avatarUrl == null
                                  ? Text(comment.user?.username[0].toUpperCase() ?? '?')
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(comment.user?.username ?? 'Anonymous',
                                          style: Theme.of(context).textTheme.labelMedium),
                                      const SizedBox(width: 8),
                                      Text(
                                        comment.createdAt.timeAgo,
                                        style:
                                            Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  color: AppColors.onSurfaceVariant,
                                                ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(comment.body,
                                      style: Theme.of(context).textTheme.bodyMedium),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.outline.withValues(alpha: 0.5))),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: 'Write a comment...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceVariant,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      notifier.addComment(value.trim());
                      _commentController.clear();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () {
                  if (_commentController.text.trim().isNotEmpty) {
                    notifier.addComment(_commentController.text.trim());
                    _commentController.clear();
                  }
                },
                icon: const Icon(Icons.send_rounded, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
