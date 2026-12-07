/// This file is part of the Sandy Andryanto Resto Application.
///
/// Author:     Sandy Andryanto <sandy.andryanto.official@gmail.com>
/// Copyright:  2025
///
/// For full copyright and license information,
/// please view the LICENSE.md file distributed with this source code.
///
import 'package:flutter/material.dart';

/// Row of 10 stars; the filled share is rating / maxRating.
class RatingWidget extends StatelessWidget {
  final int maxRating;
  final int rating;

  const RatingWidget({
    super.key,
    required this.maxRating,
    required this.rating,
  });

  static const int _maxStar = 10;

  @override
  Widget build(BuildContext context) {
    // maxRating is 0 when there are no sales yet; 0/0 is NaN and NaN.round() throws.
    final ratio = maxRating <= 0 ? 0.0 : (rating / maxRating).clamp(0.0, 1.0);
    final filled = (ratio * _maxStar).round().clamp(0, _maxStar);
    return Row(
      children: List.generate(_maxStar, (index) {
        return Icon(
          Icons.star,
          size: 12,
          color: index < filled ? Colors.amberAccent : Colors.grey,
        );
      }),
    );
  }
}
