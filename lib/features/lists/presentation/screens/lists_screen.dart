import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/list_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../shared/models/list_model.dart';

class ListsScreen extends ConsumerStatefulWidget {
  const ListsScreen({super.key});

  @override
  ConsumerState<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends ConsumerState<ListsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(userListsProvider.notifier).loadUserLists();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userListsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Lists')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateListDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('New List'),
      ),
      body: state.isLoading
          ? const AppLoadingIndicator()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () => ref.read(userListsProvider.notifier).loadUserLists(),
                )
              : state.lists.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.list_alt_rounded,
                              size: 64,
                              color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          Text('No lists yet',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('Create your first movie list',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  )),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.lists.length,
                      itemBuilder: (context, index) {
                        final list = state.lists[index];
                        return _ListCard(
                          list: list,
                          onTap: () => context.push('/lists/${list.id}'),
                          onDelete: () {
                            ref.read(userListsProvider.notifier).deleteList(list.id);
                          },
                        );
                      },
                    ),
    );
  }

  Future<void> _showCreateListDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Create New List',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'List Name',
                hintText: 'My Favorite Movies',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'A collection of...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  ref.read(userListsProvider.notifier).createList(
                        name: nameController.text.trim(),
                        description: descController.text.trim().isNotEmpty
                            ? descController.text.trim()
                            : null,
                      );
                  Navigator.pop(context);
                }
              },
              child: const Text('Create List'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  final MovieListModel list;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _ListCard({
    required this.list,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            list.isSystem
                ? _systemIcon(list.systemType)
                : Icons.list_alt_rounded,
            color: AppColors.primary,
          ),
        ),
        title: Text(list.name),
        subtitle: Text(
          '${list.movieCount} movies${list.isPrivate ? ' · Private' : ''}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
        trailing: list.isSystem
            ? null
            : IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                onPressed: onDelete,
              ),
      ),
    );
  }

  IconData _systemIcon(SystemListType? type) {
    switch (type) {
      case SystemListType.watchlist:
        return Icons.bookmark_rounded;
      case SystemListType.liked:
        return Icons.favorite_rounded;
      case SystemListType.watched:
        return Icons.check_circle_rounded;
      default:
        return Icons.list_alt_rounded;
    }
  }
}
