import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onRatingChanged;
  final double starSize;

  const RatingStars({
    super.key,
    required this.rating,
    required this.onRatingChanged,
    this.starSize = 34,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final starValue = index + 1;
        final isSelected = starValue <= rating;

        return InkWell(
          onTap: onRatingChanged == null
              ? null
              : () => onRatingChanged!(starValue),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: AnimatedScale(
              scale: isSelected ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
                  key: ValueKey('star_${starValue}_$isSelected'),
                  size: starSize,
                  color: isSelected
                      ? const Color(0xFFF5B800)
                      : const Color(0xFF7CB9E8),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
