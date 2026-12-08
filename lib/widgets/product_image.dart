import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';

IconData iconForCategory(String category) {
  switch (category) {
    case 'smartphones':
      return CupertinoIcons.device_phone_portrait;
    case 'laptops':
      return CupertinoIcons.device_laptop;
    case 'mobile-accessories':
      return CupertinoIcons.headphones;
    case 'furniture':
      return CupertinoIcons.bed_double;
    case 'home-decoration':
      return CupertinoIcons.lightbulb;
    case 'groceries':
      return CupertinoIcons.cart;
    default:
      return CupertinoIcons.bag;
  }
}

class ProductImage extends StatelessWidget {
  final Product product;
  final double iconSize;
  final double radius;

  const ProductImage({
    super.key,
    required this.product,
    this.iconSize = 44,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    // Hero : l'image "voyage" de la carte vers la page détail et revient au même endroit
    return Hero(
      tag: 'product-image-${product.id}',
      child: Container(
        width: double.infinity, // prend toute la largeur disponible
        decoration: BoxDecoration(
          color: primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Icon(iconForCategory(product.category), size: iconSize, color: primary),
      ),
    );
  }
}
