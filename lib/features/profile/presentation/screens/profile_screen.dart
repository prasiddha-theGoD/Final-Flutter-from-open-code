import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../providers/profile_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/models/user_model.dart';
import '../../../../shared/models/review_model.dart';
import '../../../movies/presentation/widgets/star_rating.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String username;

  const ProfileScreen({super.key, required this.username});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    Future.microtask(() {
      ref.read(userProfileProvider(widget.username).notifier).loadProfile();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userProfileProvider(widget.username));

    return Scaffold(
      body: state.isLoading
          ? const AppLoadingIndicator()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () =>
                      ref.read(userProfileProvider(widget.username).notifier).loadProfile(),
                )
              : NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) => [
                    SliverAppBar(
                      expandedHeight: 220,
                      pinned: true,
                      flexibleSpace: FlexibleSpaceBar(
                        background: _buildHeader(state),
                      ),
                      bottom: TabBar(
                        controller: _tabController,
                        tabs: const [
                          Tab(text: 'Activity'),
                          Tab(text: 'Reviews'),
                          Tab(text: 'Lists'),
                          Tab(text: 'Stats'),
                        ],
                      ),
                    ),
                  ],
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildActivityTab(state),
                      _buildReviewsTab(state),
                      _buildListsTab(state),
                      _buildStatsTab(state),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(UserProfileState state) {
    final user = state.user!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: user.avatarUrl != null
                ? CachedNetworkImageProvider(user.avatarUrl!)
                : null,
            child: user.avatarUrl == null
                ? Text(user.username[0].toUpperCase(),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600))
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(user.username,
                        style: Theme.of(context).textTheme.titleLarge),
                    if (user.role.isModeratorOrHigher) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.verified_rounded,
                          size: 18, color: AppColors.verifiedBadge),
                    ],
                  ],
                ),
                if (user.bio != null && user.bio!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(user.bio!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 8),
                PrimaryButton(
                  label: state.isFollowing ? 'Following' : 'Follow',
                  isOutlined: state.isFollowing,
                  height: 32,
                  onPressed: () =>
                      ref.read(userProfileProvider(widget.username).notifier).toggleFollow(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTab(UserProfileState state) {
    return const Center(child: Text('Activity coming soon'));
  }

  Widget _buildReviewsTab(UserProfileState state) {
    if (state.reviews.isEmpty) {
      return Center(
        child: Text('No reviews yet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                )),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.reviews.length,
      itemBuilder: (context, index) {
        final review = state.reviews[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StarRatingDisplay(rating: review.rating, size: 14, showValue: false),
                    const SizedBox(width: 8),
                    Text(review.rating.toStringAsFixed(1),
                        style: const TextStyle(color: AppColors.starActive)),
                    const Spacer(),
                    Text(review.createdAt.timeAgo,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            )),
                  ],
                ),
                if (review.body != null && review.body!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(review.body!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildListsTab(UserProfileState state) {
    if (state.lists.isEmpty) {
      return Center(
        child: Text('No lists yet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                )),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.lists.length,
      itemBuilder: (context, index) {
        final list = state.lists[index];
        return ListTile(
          onTap: () => context.push('/lists/${list.id}'),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.list_alt_rounded, color: AppColors.primary),
          ),
          title: Text(list.name),
          subtitle: Text('${list.movieCount} movies'),
        );
      },
    );
  }

  Widget _buildStatsTab(UserProfileState state) {
    final stats = state.stats;
    if (stats == null) {
      return Center(
        child: Text('No stats available',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                )),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _StatCard(label: 'Films Watched', value: '${stats['totalWatched'] ?? 0}'),
          const SizedBox(height: 12),
          _StatCard(label: 'Reviews Written', value: '${stats['totalReviews'] ?? 0}'),
          const SizedBox(height: 12),
          _StatCard(label: 'Lists Created', value: '${stats['totalLists'] ?? 0}'),
          const SizedBox(height: 12),
          _StatCard(label: 'Followers', value: '${stats['followers'] ?? 0}'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyLarge),
            Text(value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.primary,
                    )),
          ],
        ),
      ),
    );
  }
}
