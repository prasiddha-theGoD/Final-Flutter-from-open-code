import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/list_provider.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/models/movie_model.dart';
import '../../../../core/widgets/primary_button.dart';

class ListDetailScreen extends ConsumerStatefulWidget {
  final String id;

  const ListDetailScreen({super.key, required this.id});

  @override
  ConsumerState<ListDetailScreen> createState() => _ListDetailScreenState();
}

class _ListDetailScreenState extends ConsumerState<ListDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(listDetailProvider(widget.id).notifier).loadListDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(listDetailProvider(widget.id));

    return Scaffold(
      appBar: AppBar(title: Text(state.list?.name ?? 'List')),
      body: state.isLoading
          ? const AppLoadingIndicator()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () =>
                      ref.read(listDetailProvider(widget.id).notifier).loadListDetail(),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (state.list!.description != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Text(state.list!.description!,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                )),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '${state.movies.length} movies',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: state.movies.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.movie_off_rounded,
                                      size: 64,
                                      color: AppColors.onSurfaceVariant.withValues(alpha: 0.5)),
                                  const SizedBox(height: 16),
                                  Text('No movies in this list',
                                      style: Theme.of(context).textTheme.titleMedium),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: state.movies.length,
                              separatorBuilder: (_, __) => const Divider(),
                              itemBuilder: (context, index) {
                                final movieRaw = state.movies[index] as Map<String, dynamic>;
                                final movie = MovieModel.fromJson(movieRaw);
                                return ListTile(
                                  onTap: () => context.push('/movies/${movie.id}'),
                                  leading: ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: Image.network(
                                      Helpers.tmdbImageUrl(movie.posterUrl, size: TMDBImageSize.w92),
                                      width: 48,
                                      height: 72,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 48,
                                        height: 72,
                                        color: AppColors.surfaceVariant,
                                        child: const Icon(Icons.movie_outlined, size: 20),
                                      ),
                                    ),
                                  ),
                                  title: Text(movie.title),
                                  subtitle: movie.releaseDate != null
                                      ? Text(movie.releaseDate!.substring(0, 4),
                                          style: Theme.of(context).textTheme.bodySmall)
                                      : null,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (movie.tmdbRating > 0) ...[
                                        const Icon(Icons.star_rounded,
                                            size: 16, color: AppColors.starActive),
                                        const SizedBox(width: 4),
                                        Text(Helpers.formatRating(movie.tmdbRating)),
                                      ],
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
