import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/colors.dart';
import 'constants.dart';

class Helpers {
  Helpers._();

  static String tmdbImageUrl(String? path, {TMDBImageSize size = TMDBImageSize.w500}) {
    if (path == null || path.isEmpty) return '';
    return '${AppConstants.tmdbImageBaseUrl}/${size.value}$path';
  }

  static String formatRuntime(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return '${hours}h ${mins}m';
    }
    return '${mins}m';
  }

  static String formatRating(double rating) {
    return rating.toStringAsFixed(1);
  }

  static String formatVoteCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  static List<Color> genreColors(String genre) {
    final map = <String, List<Color>>{
      'Action': [const Color(0xFFE53935), const Color(0xFFFF6F61)],
      'Adventure': [const Color(0xFFFF8F00), const Color(0xFFFFB74D)],
      'Animation': [const Color(0xFF4FC3F7), const Color(0xFF81D4FA)],
      'Comedy': [const Color(0xFFFFCA28), const Color(0xFFFFE082)],
      'Crime': [const Color(0xFF424242), const Color(0xFF757575)],
      'Documentary': [const Color(0xFF66BB6A), const Color(0xFFA5D6A7)],
      'Drama': [const Color(0xFF5C6BC0), const Color(0xFF9FA8DA)],
      'Family': [const Color(0xFFEC407A), const Color(0xFFF48FB1)],
      'Fantasy': [const Color(0xFFAB47BC), const Color(0xFFCE93D8)],
      'History': [const Color(0xFF8D6E63), const Color(0xFFBCAAA4)],
      'Horror': [const Color(0xFF1A1A1A), const Color(0xFF424242)],
      'Music': [const Color(0xFF42A5F5), const Color(0xFF90CAF9)],
      'Mystery': [const Color(0xFF37474F), const Color(0xFF607D8B)],
      'Romance': [const Color(0xFFEF5350), const Color(0xFFE57373)],
      'Science Fiction': [const Color(0xFF26C6DA), const Color(0xFF80DEEA)],
      'Thriller': [const Color(0xFF311B92), const Color(0xFF5E35B1)],
      'War': [const Color(0xFF4E342E), const Color(0xFF795548)],
      'Western': [const Color(0xFFA1887F), const Color(0xFFD7CCC8)],
    };
    return map[genre] ?? [AppColors.primary, AppColors.primaryContainer];
  }
}

enum TMDBImageSize {
  w92('w92'),
  w154('w154'),
  w185('w185'),
  w342('w342'),
  w500('w500'),
  w780('w780'),
  original('original');

  const TMDBImageSize(this.value);
  final String value;
}

extension MovieUtils on Map<String, dynamic> {
  String? get posterUrl => this['poster_path'] != null
      ? Helpers.tmdbImageUrl(this['poster_path'] as String)
      : null;
  String? get backdropUrl => this['backdrop_path'] != null
      ? Helpers.tmdbImageUrl(this['backdrop_path'] as String, size: TMDBImageSize.w780)
      : null;
  String get displayTitle => (this['title'] ?? 'Unknown') as String;
  double get displayRating => (this['vote_average'] ?? 0.0).toDouble();
}
