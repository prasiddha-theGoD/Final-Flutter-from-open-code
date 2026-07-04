import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../providers/movie_detail_provider.dart';
import '../widgets/star_rating.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../home/presentation/widgets/film_card.dart';

class MovieDetailScreen extends ConsumerStatefulWidget {
  final String id;

  const MovieDetailScreen({super.key, required this.id});

  @override
  ConsumerState<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends ConsumerState<MovieDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(movieDetailProvider(widget.id).notifier).loadMovieDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(movieDetailProvider(widget.id));

    return Scaffold(
      body: state.isLoading
          ? const AppLoadingIndicator()
          : state.error != null
              ? AppErrorWidget(
                  message: state.error!,
                  onRetry: () =>
                      ref.read(movieDetailProvider(widget.id).notifier).loadMovieDetail(),
                )
              : _buildContent(state, context),
    );
  }

  Widget _buildContent(MovieDetailState state, BuildContext context) {
    final movie = state.movie!;
    final backdropUrl = Helpers.tmdbImageUrl(movie.backdropUrl,
        size: TMDBImageSize.w780);
    final posterUrl = Helpers.tmdbImageUrl(movie.posterUrl);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                CachedNetworkImage(
                  imageUrl: backdropUrl,
                  fit: BoxFit.cover,
                  color: Colors.black.withValues(alpha: 0.4),
                  colorBlendMode: BlendMode.darken,
                ),
                Positioned(
                  left: 16,
                  bottom: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: posterUrl,
                          width: 100,
                          height: 150,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: MediaQuery.of(context).size.width - 148,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              movie.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            if (movie.releaseDate != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                movie.releaseDate!.substring(0, 4),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const StarRatingDisplay(rating: 4.0, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      Helpers.formatRating(movie.tmdbRating),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.starActive,
                          ),
                    ),
                    const Spacer(),
                    _ActionChip(
                      icon: state.isInWatchlist
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_outline_rounded,
                      label: 'Watchlist',
                      isActive: state.isInWatchlist,
                      onTap: () =>
                          ref.read(movieDetailProvider(widget.id).notifier).toggleWatchlist(),
                    ),
                    const SizedBox(width: 8),
                    _ActionChip(
                      icon: state.isInWatched
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      label: 'Watched',
                      isActive: state.isInWatched,
                      onTap: () =>
                          ref.read(movieDetailProvider(widget.id).notifier).toggleWatched(),
                    ),
                    const SizedBox(width: 8),
                    _ActionChip(
                      icon: state.isInLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_outline_rounded,
                      label: 'Like',
                      isActive: state.isInLiked,
                      onTap: () =>
                          ref.read(movieDetailProvider(widget.id).notifier).toggleLiked(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: movie.genres
                      .map((genre) => Chip(
                            label: Text(genre, style: const TextStyle(fontSize: 12)),
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
                if (movie.runtime != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          size: 16, color: AppColors.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        Helpers.formatRuntime(movie.runtime!),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
                if (movie.description != null && movie.description!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    movie.description!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                        ),
                  ),
                ],
                const SizedBox(height: 24),
                ...state.cast.isNotEmpty
                    ? [
                        Text('Cast & Crew',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.cast.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              final cast = state.cast[index];
                              return GestureDetector(
                                onTap: () => context.push('/people/${cast.personId}'),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 32,
                                      backgroundImage: cast.profileImage != null
                                          ? CachedNetworkImageProvider(
                                              Helpers.tmdbImageUrl(cast.profileImage!))
                                          : null,
                                      child: cast.profileImage == null
                                          ? const Icon(Icons.person)
                                          : null,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(cast.name,
                                        style: const TextStyle(fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                    if (cast.characterName != null)
                                      Text(cast.characterName!,
                                          style: TextStyle(
                                              fontSize: 10,
                                              color: AppColors.onSurfaceVariant),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ]
                    : [],
                if (state.reviews.isNotEmpty) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reviews', style: Theme.of(context).textTheme.titleLarge),
                      TextButton(
                        onPressed: () => context.push('/movies/${widget.id}/reviews'),
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...state.reviews.take(3).map((review) => _ReviewCard(review: review)),
                ],
                const SizedBox(height: 24),
                if (state.similarMovies.isNotEmpty) ...[
                  Text('Similar Movies',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 260,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.similarMovies.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) =>
                          FilmCard(movie: state.similarMovies[index]),
                    ),
                  ),
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withValues(alpha: 0.2)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? AppColors.primary : AppColors.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundImage: review.user?.avatarUrl != null
                      ? NetworkImage(review.user!.avatarUrl!)
                      : null,
                  child: review.user?.avatarUrl == null
                      ? Text(review.user?.username[0].toUpperCase() ?? '?')
                      : null,
                ),
                const SizedBox(width: 8),
                Text(review.user?.username ?? 'Anonymous',
                    style: Theme.of(context).textTheme.labelLarge),
                const Spacer(),
                StarRatingDisplay(rating: review.rating, size: 12, showValue: false),
                const SizedBox(width: 4),
                Text(review.rating.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 12, color: AppColors.starActive)),
              ],
            ),
            if (review.body != null && review.body!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                review.body!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
