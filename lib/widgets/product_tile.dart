import 'package:flutter/material.dart';
import '../models/product.dart';
import 'favorite_button.dart';
import 'pressable.dart';
import 'price_text.dart';
import 'product_image.dart';
import 'rating_stars.dart';

class ProductTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductTile({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: ProductImage(product: product)),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: PriceText(product: product),
            ),
            Row(
              children: [
                const SizedBox(width: 4),
                // réduit les étoiles si la case est trop étroite, au lieu de déborder
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: RatingStars(rating: product.rating),
                  ),
                ),
                FavoriteButton(productId: product.id),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// Grille produits : 2 colonnes (1 si le texte est très agrandi), hauteur suivant la taille du texte.
SliverGridDelegate productGridDelegate(BuildContext context) {
  final textScale = MediaQuery.textScalerOf(context).scale(1);
  final columns = textScale > 1.6 ? 1 : 2;
  final width = MediaQuery.sizeOf(context).width;
  final tileWidth = (width - 32 - 14 * (columns - 1)) / columns;
  final imageHeight = columns == 1 ? tileWidth * 0.6 : tileWidth * 0.85;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    mainAxisSpacing: 14,
    crossAxisSpacing: 14,
    mainAxisExtent: imageHeight + 30 + 40 * textScale + (17 * textScale).clamp(44, 200),
  );
}
