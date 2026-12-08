import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';
import '../widgets/favorite_button.dart';
import '../widgets/pressable.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final inStock = product.inStock;
    final stockColor = inStock ? const Color(0xFF34C759) : const Color(0xFFFF3B30);

    return Scaffold(
      // le contenu défile sous les barres translucides
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: CupertinoNavigationBar(
        previousPageTitle: 'MiniShop',
        backgroundColor: background.withValues(alpha: 0.8),
        border: null,
        trailing: const FavoriteButton(),
      ),
      // padding null : la ListView ajoute elle-même la hauteur des barres
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 280,
                  child: ProductImage(product: product, iconSize: 96, radius: 24),
                ),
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
                  children: [
                    Text(
                      product.formattedPrice,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        color: scheme.primary,
                      ),
                    ),
                    const Spacer(), // pousse les étoiles à droite
                    RatingStars(rating: product.rating, size: 16),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
    final scheme = Theme.of(context).colorScheme;
    final enabled = product.inStock;
    final fg = enabled ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      enabled: enabled,
      child: Pressable(
        onTap: enabled // null : le bouton est grisé
            ? () {
                HapticFeedback.mediumImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    content: Text('${product.title} ajouté au panier'),
                  ),
                );
              }
            : null,
        child: Container(
          height: 54,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: enabled ? scheme.primary : scheme.onSurface.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.bag_badge_plus, color: fg, size: 20),
              const SizedBox(width: 8),
              Text(
                'Ajouter au panier',
                style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
