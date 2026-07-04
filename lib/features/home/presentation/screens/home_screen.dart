import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_provider.dart';
import '../widgets/film_row.dart';
import '../widgets/promo_banner.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/theme/colors.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(homeProvider.notifier).loadHomeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeProvider);

    return RefreshIndicator(
      onRefresh: () => ref.read(homeProvider.notifier).loadHomeData(),
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.movie_creation_rounded,
                      size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                const Text('FilmMosaic'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {},
              ),
            ],
          ),
          if (state.isLoading && state.popularMovies.isEmpty)
            const SliverFillRemaining(
              child: AppLoadingIndicator(),
            )
          else if (state.error != null && state.popularMovies.isEmpty)
            SliverFillRemaining(
              child: AppErrorWidget(
                message: state.error!,
                onRetry: () => ref.read(homeProvider.notifier).loadHomeData(),
              ),
            )
          else ...[
            SliverToBoxAdapter(child: _buildContent(state)),
          ],
        ],
      ),
    );
  }

  Widget _buildContent(HomeState state) {
    final sections = <Widget>[];

    sections.add(const PromoBanner());
    sections.add(const SizedBox(height: 8));

    if (state.recommendedMovies.isNotEmpty) {
      sections.add(FilmRow(
        title: 'Recommended for You',
        movies: state.recommendedMovies,
        seeAllRoute: '/movies/recommended',
      ));
      sections.add(const SizedBox(height: 16));
    }

    if (state.popularMovies.isNotEmpty) {
      sections.add(FilmRow(
        title: 'Popular',
        movies: state.popularMovies,
        seeAllRoute: '/movies/popular',
      ));
      sections.add(const SizedBox(height: 16));
    }

    if (state.newReleases.isNotEmpty) {
      sections.add(FilmRow(
        title: 'New Releases',
        movies: state.newReleases,
        seeAllRoute: '/movies/new-releases',
      ));
      sections.add(const SizedBox(height: 16));
    }

    if (state.topRatedMovies.isNotEmpty) {
      sections.add(FilmRow(
        title: 'Top Rated',
        movies: state.topRatedMovies,
        seeAllRoute: '/movies/top-rated',
      ));
      sections.add(const SizedBox(height: 16));
    }

    if (state.nepaliTrending.isNotEmpty) {
      sections.add(FilmRow(
        title: 'Trending Nepali Films',
        movies: state.nepaliTrending,
        seeAllRoute: '/movies/nepali',
      ));
      sections.add(const SizedBox(height: 16));
    }

    sections.add(const SizedBox(height: 80));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: sections,
    );
  }
}
