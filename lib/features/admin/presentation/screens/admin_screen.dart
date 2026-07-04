import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/admin_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    Future.microtask(() {
      ref.read(adminProvider.notifier).loadDashboard();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Dashboard'),
            Tab(text: 'Users'),
            Tab(text: 'Reviews'),
            Tab(text: 'Flagged'),
          ],
        ),
      ),
      body: state.isLoading
          ? const AppLoadingIndicator()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () => ref.read(adminProvider.notifier).loadDashboard(),
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _DashboardTab(stats: state.stats),
                    _UsersTab(
                      users: state.users,
                      onRoleChanged: (userId, role) {
                        ref.read(adminProvider.notifier).updateUserRole(userId, role);
                      },
                      onBan: (userId) {
                        ref.read(adminProvider.notifier).banUser(userId);
                      },
                    ),
                    _ReviewsTab(reviews: state.reviews),
                    _FlaggedTab(flaggedReviews: state.flaggedReviews),
                  ],
                ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  final Map<String, dynamic>? stats;

  const _DashboardTab({this.stats});

  @override
  Widget build(BuildContext context) {
    if (stats == null) {
      return const Center(child: Text('No stats available'));
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _StatCard(title: 'Total Users', value: '${stats!['totalUsers'] ?? 0}', icon: Icons.people),
          _StatCard(title: 'Total Movies', value: '${stats!['totalMovies'] ?? 0}', icon: Icons.movie),
          _StatCard(title: 'Total Reviews', value: '${stats!['totalReviews'] ?? 0}', icon: Icons.rate_review),
          _StatCard(title: 'New This Week', value: '${stats!['newThisWeek'] ?? 0}', icon: Icons.trending_up),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: AppColors.primary),
            const SizedBox(height: 8),
            Text(value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    )),
            const SizedBox(height: 4),
            Text(title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    )),
          ],
        ),
      ),
    );
  }
}

class _UsersTab extends StatelessWidget {
  final List<UserModel> users;
  final Function(String, String) onRoleChanged;
  final Function(String) onBan;

  const _UsersTab({
    required this.users,
    required this.onRoleChanged,
    required this.onBan,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(user.username[0].toUpperCase()),
            ),
            title: Text(user.username),
            subtitle: Text('${user.email} · ${user.role.displayName}'),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'moderator', child: Text('Set Moderator')),
                const PopupMenuItem(value: 'user', child: Text('Set User')),
                const PopupMenuItem(value: 'ban', child: Text('Ban User')),
              ],
              onSelected: (value) {
                if (value == 'ban') {
                  onBan(user.id.toString());
                } else {
                  onRoleChanged(user.id.toString(), value as String);
                }
              },
            ),
          ),
        );
      },
    );
  }
}

class _ReviewsTab extends StatelessWidget {
  final List<ReviewModel> reviews;

  const _ReviewsTab({required this.reviews});

  @override
  Widget build(BuildContext context) {
    if (reviews.isEmpty) {
      return Center(child: Text('No reviews',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              )));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(review.user?.username ?? 'Anonymous'),
            subtitle: Text('Rating: ${review.rating} · ${review.createdAt.timeAgo}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }
}

class _FlaggedTab extends StatelessWidget {
  final List<ReviewModel> flaggedReviews;

  const _FlaggedTab({required this.flaggedReviews});

  @override
  Widget build(BuildContext context) {
    if (flaggedReviews.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.flag_outlined,
                size: 64, color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text('No flagged reviews',
                style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: flaggedReviews.length,
      itemBuilder: (context, index) {
        final review = flaggedReviews[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.flag_rounded, color: AppColors.error),
            title: Text(review.user?.username ?? 'Anonymous'),
            subtitle: Text(review.body ?? 'No content'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }
}
