import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme.dart';

// Prix remisé puis prix d'origine barré, sur une ligne : même prix partout
// (grille, listes, fiche, panier).
class PriceText extends StatelessWidget {
  final Product product;
  final double fontSize;

  const PriceText({super.key, required this.product, this.fontSize = 15});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: product.formattedDiscountedPrice,
            style: display(fontSize + 1, weight: 680, color: scheme.primary),
          ),
          const TextSpan(text: '  '), // espace hors du barré
          TextSpan(
            text: product.formattedPrice,
            style: TextStyle(
              fontSize: fontSize - 3,
              color: scheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
              decorationColor: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      style: TextStyle(fontSize: fontSize),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      semanticsLabel:
          '${product.formattedDiscountedPrice}, au lieu de ${product.formattedPrice}',
    );
  }
}
