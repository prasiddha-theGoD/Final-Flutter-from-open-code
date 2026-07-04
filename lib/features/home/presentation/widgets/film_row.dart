import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../shared/models/movie_model.dart';
import 'film_card.dart';

class FilmRow extends StatelessWidget {
  final String title;
  final List<MovieModel> movies;
  final String? seeAllRoute;

  const FilmRow({
    super.key,
    required this.title,
    required this.movies,
    this.seeAllRoute,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (seeAllRoute != null)
                TextButton(
                  onPressed: () => context.push(seeAllRoute!),
                  child: const Text('See All'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 260,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 16, right: 8),
            itemCount: movies.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilmCard(movie: movies[index]),
            ),
          ),
        ),
      ],
    );
  }
}
