import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../../core/theme/colors.dart';

class StarRatingWidget extends StatelessWidget {
  final double rating;
  final double itemSize;
  final bool interactive;
  final ValueChanged<double>? onRatingUpdate;

  const StarRatingWidget({
    super.key,
    required this.rating,
    this.itemSize = 24,
    this.interactive = false,
    this.onRatingUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      initialRating: rating,
      minRating: 0.5,
      direction: Axis.horizontal,
      allowHalfRating: true,
      itemCount: 10,
      itemSize: itemSize,
      ignoreGestures: !interactive,
      unratedColor: AppColors.starInactive,
      itemBuilder: (context, index) {
        return const Icon(
          Icons.star_rounded,
          color: AppColors.starActive,
        );
      },
      onRatingUpdate: onRatingUpdate ?? (_) {},
      glow: false,
    );
  }
}

class StarRatingDisplay extends StatelessWidget {
  final double rating;
  final double size;
  final bool showValue;

  const StarRatingDisplay({
    super.key,
    required this.rating,
    this.size = 16,
    this.showValue = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(10, (index) {
          final starIndex = (index + 1) / 2;
          final isHalf = index.isOdd;
          final filled = rating >= starIndex;
          final halfFilled = isHalf && rating >= starIndex - 0.5 && rating < starIndex;

          return SizedBox(
            width: size * 0.5,
            child: Icon(
              filled
                  ? Icons.star_rounded
                  : halfFilled
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
              size: size,
              color: AppColors.starActive,
            ),
          );
        }),
        if (showValue) ...[
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size * 0.9,
              fontWeight: FontWeight.w600,
              color: AppColors.starActive,
            ),
          ),
        ],
      ],
    );
  }
}
