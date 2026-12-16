import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';
import 'product_image.dart';

// Ligne produit pour les listes iOS (recherche, favoris, panier).
class ProductRow extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final Widget? subtitle;
  final Widget? trailing;

  const ProductRow({super.key, required this.product, this.onTap, this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      leadingSize: 56,
      leading: ProductImage(product: product),
      title: Text(product.title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: subtitle ??
          Text(
            product.formattedPrice,
            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w500),
          ),
      trailing: trailing ?? const CupertinoListTileChevron(),
      onTap: onTap,
    );
  }
}
