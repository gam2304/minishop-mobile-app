import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/shop_state.dart';
import '../models/product.dart';
import '../widgets/cart_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

// Ouvre la fiche par-dessus la barre d'onglets (navigateur racine), comme sur iOS.
void openProduct(BuildContext context, Product product, {String? from}) {
  Navigator.of(context, rootNavigator: true).push(
    CupertinoPageRoute(
      builder: (_) => ProductDetailScreen(product: product, backLabel: from),
    ),
  );
}

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final String? backLabel;

  const ProductDetailScreen({super.key, required this.product, this.backLabel});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final inStock = product.inStock;
    final stockColor = inStock
        ? const Color(0xFF34C759)
        : const Color(0xFFFF3B30);

    return Scaffold(
      // le contenu défile sous les barres translucides
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: CupertinoNavigationBar(
        previousPageTitle: backLabel ?? 'Retour',
        backgroundColor: background.withValues(alpha: 0.8),
        border: null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FavoriteButton(productId: product.id),
            const CartButton(),
          ],
        ),
      ),
      // padding null : la ListView ajoute elle-même la hauteur des barres
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 280, child: ProductImage(product: product)),
                const SizedBox(height: 24),
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 28,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6, // texte large : interlettrage resserré
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // prix d'origine barré, puis prix remisé dessous
                          // Wrap : passe à la ligne si le texte est agrandi
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            children: [
                              Text(
                                product.formattedPrice,
                                semanticsLabel:
                                    "Prix d'origine ${product.formattedPrice}",
                                style: TextStyle(
                                  fontSize: 17,
                                  color: scheme.onSurfaceVariant,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: scheme.onSurfaceVariant,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFF3B30)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '-${(Product.discountRate * 100).round()} %',
                                  style: const TextStyle(
                                    color: Color(0xFFFF3B30),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            product.formattedDiscountedPrice,
                            semanticsLabel:
                                'Prix remisé ${product.formattedDiscountedPrice}',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, left: 8),
                      child: RatingStars(rating: product.rating, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: stockColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        inStock
                            ? CupertinoIcons.checkmark_circle_fill
                            : CupertinoIcons.xmark_circle_fill,
                        size: 14,
                        color: stockColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        inStock ? 'En stock' : 'Rupture de stock',
                        style: TextStyle(
                          color: stockColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  product.description,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.45,
                    color: scheme.onSurface.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            color: background.withValues(alpha: 0.75),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: _AddToCartButton(product: product),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  final Product product;
  const _AddToCartButton({required this.product});

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: 'Ajouter au panier',
      icon: CupertinoIcons.cart_badge_plus,
      onTap: product.inStock
          ? () {
              if (addToCart(product)) {
                HapticFeedback.mediumImpact(); // la pastille du panier "pop" dans la barre
                showToast(context, '${product.title} ajouté au panier');
              } else {
                HapticFeedback.heavyImpact();
                showToast(
                  context,
                  'Stock maximum atteint (${product.stock})',
                  icon: CupertinoIcons.exclamationmark_circle_fill,
                );
              }
            }
          : null,
    );
  }
}
