import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Rating Stars display and interactive selector
class RatingStars extends StatelessWidget {
  final double rating;
  final int maxRating;
  final double size;
  final ValueChanged<int>? onRatingSelected;
  final bool isInteractive;

  const RatingStars({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.size = 18,
    this.onRatingSelected,
    this.isInteractive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starValue = index + 1;
        IconData iconData;
        Color iconColor;

        if (rating >= starValue) {
          iconData = Icons.star_rounded;
          iconColor = AppColors.warning;
        } else if (rating > index && rating < starValue) {
          iconData = Icons.star_half_rounded;
          iconColor = AppColors.warning;
        } else {
          iconData = Icons.star_outline_rounded;
          iconColor = AppColors.borderLight;
        }

        final starIcon = Icon(
          iconData,
          size: size,
          color: iconColor,
        );

        if (isInteractive && onRatingSelected != null) {
          return InkWell(
            onTap: () => onRatingSelected!(starValue),
            borderRadius: BorderRadius.circular(size),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: starIcon,
            ),
          );
        }

        return starIcon;
      }),
    );
  }
}
