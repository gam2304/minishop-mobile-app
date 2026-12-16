import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/products_data.dart';
import '../data/shop_state.dart';
import '../models/product.dart';
import '../theme.dart';
import '../utils/catalog_utils.dart';
import '../widgets/cart_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_image.dart';
import '../widgets/product_tile.dart';
import '../widgets/rating_stars.dart';
import 'main_shell.dart';

// Ouvre la fiche par-dessus la barre d'onglets (navigateur racine), comme sur iOS.
void openProduct(BuildContext context, Product product, {String? from}) {
  final page = ProductDetailScreen(product: product, backLabel: from);
  final navigator = Navigator.of(context, rootNavigator: true);
  if (MediaQuery.disableAnimationsOf(context)) {
    // mouvement réduit : simple fondu, et la photo ne traverse pas l'écran
    navigator.push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => HeroMode(enabled: false, child: page),
      transitionsBuilder: (_, anim, _, child) =>
          FadeTransition(opacity: anim, child: child),
    ));
    return;
  }
  navigator.push(CupertinoPageRoute(builder: (_) => page));
}

const _easeOut = Cubic(0.23, 1, 0.32, 1);

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String? backLabel; // lu par VoiceOver/TalkBack sur le bouton retour

  const ProductDetailScreen({super.key, required this.product, this.backLabel});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;
  final _similarKey = GlobalKey();

  Product get product => widget.product;

  List<Product> get _similar => [
        for (final p in products)
          if (p.category == product.category && p.id != product.id) p,
      ];

  void _add(int inCart) {
    if (setQuantity(product, inCart + _qty)) {
      HapticFeedback.mediumImpact(); // la pastille du panier "pop" sur le bouton en verre
      showToast(
        context,
        _qty == 1 ? '${product.title} ajouté au panier' : '$_qty × ${product.title} ajoutés au panier',
      );
      setState(() => _qty = 1);
    } else {
      HapticFeedback.heavyImpact();
      showToast(
        context,
        'Stock maximum atteint (${product.stock})',
        icon: CupertinoIcons.exclamationmark_circle_fill,
      );
    }
  }

  void _showSimilar() {
    final target = _similarKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 450),
      curve: _easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final top = MediaQuery.paddingOf(context).top;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final similar = _similar;
    final percent = (Product.discountRate * 100).round();

    final (availability, availabilityColor) = switch (product.stock) {
      0 => ('Rupture de stock', Palette.coral),
      <= 5 => ('Plus que ${product.stock} en stock', Palette.brass),
      _ => ('En stock', Palette.mint),
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // icônes claires sur le fond encre
      child: Scaffold(
        extendBody: true, // le contenu défile sous la barre en verre
        body: Stack(
          children: [
            ListView(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 110),
              children: [
                // la photo commence en haut : les boutons en verre flottent dessus
                Padding(
                  padding: EdgeInsets.fromLTRB(16, top + 8, 16, 0),
                  child: SizedBox(height: 380, child: ProductGallery(product: product)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.title, style: display(30, weight: 720)),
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
                                      semanticsLabel: "Prix d'origine ${product.formattedPrice}",
                                      style: TextStyle(
                                        fontSize: 17,
                                        color: scheme.onSurfaceVariant,
                                        decoration: TextDecoration.lineThrough,
                                        decorationColor: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Palette.coral.withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '-$percent %',
                                        style: const TextStyle(
                                          color: Palette.coral,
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
                                  semanticsLabel: 'Prix remisé ${product.formattedDiscountedPrice}',
                                  style: display(32, weight: 720, color: scheme.primary),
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
                      const SizedBox(height: 16),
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
                const SizedBox(height: 8),
                deckSection(
                  header: const Text('Détails'),
                  children: [
                    _InfoRow('Catégorie', categoryLabel(product.category)),
                    _InfoRow('Disponibilité', availability, color: availabilityColor),
                    const _InfoRow('Livraison', 'Gratuite'),
                  ],
                ),
                if (similar.isNotEmpty) ...[
                  Padding(
                    key: _similarKey,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Text('Dans la même catégorie', style: display(20, weight: 680)),
                  ),
                  SizedBox(
                    height: 180 + 70 * textScale,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: similar.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => SizedBox(
                        width: 160,
                        child: ProductTile(
                          product: similar[i],
                          onTap: () => openProduct(context, similar[i], from: product.title),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            // bord de défilement : le contenu s'estompe sous la barre d'état au lieu de s'y coller
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: top + 16,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Palette.ink.withValues(alpha: 0.9), Palette.ink.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
            ),
            // boutons en verre, fixes, posés sur la photo
            Positioned(
              top: top + 20,
              left: 28,
              child: GlassIconButton(
                label: widget.backLabel == null ? 'Retour' : 'Retour : ${widget.backLabel}',
                onTap: () => Navigator.of(context).maybePop(),
                child: const Icon(CupertinoIcons.chevron_back, size: 20, color: Palette.text),
              ),
            ),
            Positioned(
              top: top + 20,
              right: 28,
              child: IconTheme(
                data: const IconThemeData(color: Palette.text),
                child: Row(
                  children: [
                    GlassIconButton(child: FavoriteButton(productId: product.id)),
                    const SizedBox(width: 10),
                    GlassIconButton(
                      key: const ValueKey('detail-cart'),
                      label: 'Panier',
                      onTap: () => showCartTab(context),
                      child: const CartIcon(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: LiquidGlass(
              radius: 35,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: ValueListenableBuilder<Map<int, int>>(
                  valueListenable: cart,
                  builder: (context, items, _) => _bottomBar(items[product.id] ?? 0, similar),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bottomBar(int inCart, List<Product> similar) {
    if (!product.inStock) {
      // rupture : on propose une suite plutôt qu'un bouton grisé
      return PrimaryButton(
        label: similar.isEmpty ? 'Rupture de stock' : 'Voir des produits similaires',
        icon: CupertinoIcons.square_grid_2x2,
        onTap: similar.isEmpty ? null : _showSimilar,
      );
    }
    final room = product.stock - inCart;
    if (room <= 0) {
      return PrimaryButton(
        label: 'Tout le stock est dans le panier',
        icon: CupertinoIcons.cart_fill,
        onTap: () => showCartTab(context),
      );
    }
    final qty = _qty.clamp(1, room);
    return Row(
      children: [
        _Stepper(
          value: qty,
          max: room,
          onChanged: (v) => setState(() => _qty = v),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PrimaryButton(
            label: 'Ajouter · ${(product.discountedPrice * qty).toStringAsFixed(2)} DT',
            icon: CupertinoIcons.cart_badge_plus,
            onTap: () {
              _qty = qty;
              _add(inCart);
            },
          ),
        ),
      ],
    );
  }
}

// Quantité à ajouter : − / + dans une capsule, bornée par le stock restant.
class _Stepper extends StatelessWidget {
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _Stepper({required this.value, required this.max, required this.onChanged});

  Widget _button(IconData icon, String label, int? next) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(40, 54),
          onPressed: next == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onChanged(next);
                },
          child: Icon(icon, size: 18, color: next == null ? Palette.muted : Palette.text),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(27),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(CupertinoIcons.minus, 'Diminuer', value > 1 ? value - 1 : null),
          SizedBox(
            width: 22,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              semanticsLabel: 'Quantité $value',
              style: display(17, weight: 650, color: Palette.text),
            ),
          ),
          _button(CupertinoIcons.plus, 'Augmenter', value < max ? value + 1 : null),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _InfoRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      title: Text(label),
      additionalInfo: Text(
        value,
        style: TextStyle(color: color ?? Palette.muted, fontWeight: color == null ? null : FontWeight.w600),
      ),
    );
  }
}
