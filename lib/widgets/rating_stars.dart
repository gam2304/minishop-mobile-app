import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double? rating;
  final double size;

  const RatingStars({super.key, required this.rating, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final r = rating;
    if (r == null) {
      return Text('Pas encore noté', style: TextStyle(color: secondary, fontSize: 13));
    }

    return Semantics(
      label: 'Note ${r.toStringAsFixed(1)} sur 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              r >= i
                  ? CupertinoIcons.star_fill
                  : r >= i - 0.5
                      ? CupertinoIcons.star_lefthalf_fill
                      : CupertinoIcons.star,
              size: size,
              color: const Color(0xFFFF9F0A), // orange système iOS
            ),
          const SizedBox(width: 4),
          Text(
            r.toStringAsFixed(1),
            style: TextStyle(color: secondary, fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
