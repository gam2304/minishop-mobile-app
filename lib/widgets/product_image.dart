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

  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    // Hero : l'image "voyage" de la carte vers la page détail et revient au même endroit
    return Hero(
      tag: 'product-image-${product.id}',
      // rayon et icône calculés depuis la taille : pendant le vol Hero ils
      // se fondent image par image au lieu de sauter au début
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.biggest.shortestSide;
          final icon = Icon(
            iconForCategory(product.category),
            size: side * 0.32,
            color: primary,
          );
          final url = product.thumbnail;
          return ClipRRect(
            borderRadius: BorderRadius.circular(side * 0.1),
            child: Container(
              width: double.infinity, // prend toute la largeur disponible
              color: primary.withValues(alpha: 0.08),
              alignment: Alignment.center,
              child: url == null
                  ? icon
                  : Image.network(
                      url,
                      fit: BoxFit.contain,
                      width: double.infinity,
                      // icône pendant le chargement et en cas d'erreur
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : icon,
                      errorBuilder: (context, error, stack) => icon,
                    ),
            ),
          );
        },
      ),
    );
  }
}
