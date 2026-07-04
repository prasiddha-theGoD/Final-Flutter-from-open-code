import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../providers/feed_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/models/activity_model.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(feedProvider.notifier).loadFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(feedProvider.notifier).loadFeed(),
      child: CustomScrollView(
        slivers: [
          SliverAppBar(title: const Text('Activity Feed')),
          if (state.isLoading)
            const SliverToBoxAdapter(child: AppLoadingIndicator())
          else if (state.error != null)
            SliverToBoxAdapter(
              child: AppErrorWidget(
                message: state.error!,
                onRetry: () => ref.read(feedProvider.notifier).loadFeed(),
              ),
            )
          else if (state.activities.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.rss_feed_rounded,
                        size: 64,
                        color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    Text('No activity yet',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text('Follow users to see their activity',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            )),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _ActivityCard(activity: state.activities[index]),
                childCount: state.activities.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final ActivityModel activity;

  const _ActivityCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundImage: activity.actor?.avatarUrl != null
                ? CachedNetworkImageProvider(activity.actor!.avatarUrl!)
                : null,
            child: activity.actor?.avatarUrl == null
                ? Text(activity.actor?.username[0].toUpperCase() ?? '?')
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodyMedium,
                    children: [
                      TextSpan(
                        text: activity.actor?.username ?? 'Unknown',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      TextSpan(text: ' ${_activityMessage(activity.activityType)}'),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.createdAt.timeAgo,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          if (activity.metadata != null &&
              activity.metadata!['posterUrl'] != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: Helpers.tmdbImageUrl(
                    activity.metadata!['posterUrl'] as String,
                    size: TMDBImageSize.w92),
                width: 48,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }

  String _activityMessage(ActivityType type) {
    switch (type) {
      case ActivityType.reviewed:
        return 'reviewed a movie';
      case ActivityType.likedReview:
        return 'liked a review';
      case ActivityType.commentedOnReview:
        return 'commented on a review';
      case ActivityType.followedUser:
        return 'followed someone';
      case ActivityType.watched:
        return 'watched a movie';
      case ActivityType.addedToList:
        return 'added to a list';
    }
  }
}
