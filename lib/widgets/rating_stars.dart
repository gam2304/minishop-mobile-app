import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double? rating;

  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    final r = rating;
    if (r == null) {
      return Text('Pas encore noté', style: TextStyle(color: Colors.grey[600]));
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            r >= i
                ? Icons.star
                : r >= i - 0.5
                    ? Icons.star_half
                    : Icons.star_border,
            size: 16,
            color: Colors.amber,
          ),
        const SizedBox(width: 4),
        Text(r.toStringAsFixed(1), style: TextStyle(color: Colors.grey[600])),
      ],
    );
  }
}
