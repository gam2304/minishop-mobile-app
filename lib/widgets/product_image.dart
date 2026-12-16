import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../theme.dart';
import 'liquid_glass.dart';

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
            color: Palette.muted,
          );
          final url = product.thumbnail;
          return ClipRRect(
            borderRadius: BorderRadius.circular(side * 0.1),
            child: Container(
              width: double.infinity, // prend toute la largeur disponible
              // socle éclairé : la photo détourée semble posée sous un spot
              decoration: const BoxDecoration(gradient: Palette.spotlight),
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

// Fiche produit : jusqu'à 5 photos à faire glisser, avec des points de pagination.
// Même tag Hero que la miniature : la photo de la carte s'envole vers la galerie.
class ProductGallery extends StatefulWidget {
  final Product product;

  const ProductGallery({super.key, required this.product});

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final _page = ValueNotifier(0);

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = widget.product.gallery;
    if (urls.length < 2) {
      return GestureDetector(
        onTap: urls.isEmpty ? null : () => openPhotoViewer(context, urls, 0),
        child: ProductImage(product: widget.product),
      );
    }

    final icon = Icon(
      iconForCategory(widget.product.category),
      size: 80,
      color: Palette.muted,
    );
    return Column(
      children: [
        Expanded(
          child: Hero(
            tag: 'product-image-${widget.product.id}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: DecoratedBox(
                decoration: const BoxDecoration(gradient: Palette.spotlight),
                child: PageView.builder(
                  // bords souples : résistance au lieu d'un arrêt sec (aussi sur Android)
                  physics: const BouncingScrollPhysics(),
                  itemCount: urls.length,
                  onPageChanged: (i) => _page.value = i,
                  // toucher : plein écran avec zoom ; marge : les grandes photos ne touchent plus les bords
                  itemBuilder: (context, i) => GestureDetector(
                    onTap: () => openPhotoViewer(context, urls, i),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Image.network(
                        urls[i],
                        fit: BoxFit.contain,
                        semanticLabel: 'Photo ${i + 1} sur ${urls.length}',
                        loadingBuilder: (context, child, progress) =>
                            progress == null ? child : Center(child: icon),
                        errorBuilder: (context, error, stack) =>
                            Center(child: icon),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // sous la photo, pour ne jamais la recouvrir
        ValueListenableBuilder<int>(
          valueListenable: _page,
          builder: (context, page, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < urls.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == page ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == page
                        ? Palette.brass
                        : Palette.brass.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}


// Photos en plein écran : glisser pour changer, pincer pour zoomer (x4).
void openPhotoViewer(BuildContext context, List<String> urls, int initial) {
  Navigator.of(context, rootNavigator: true).push(PageRouteBuilder(
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, _, _) => _PhotoViewer(urls: urls, initial: initial),
    transitionsBuilder: (_, anim, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: anim, curve: const Cubic(0.23, 1, 0.32, 1)),
      child: child,
    ),
  ));
}

class _PhotoViewer extends StatelessWidget {
  final List<String> urls;
  final int initial;

  const _PhotoViewer({required this.urls, required this.initial});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.ink,
      body: Stack(
        children: [
          PageView.builder(
            controller: PageController(initialPage: initial),
            physics: const BouncingScrollPhysics(),
            itemCount: urls.length,
            itemBuilder: (context, i) => InteractiveViewer(
              maxScale: 4,
              child: Center(
                child: Image.network(
                  urls[i],
                  fit: BoxFit.contain,
                  semanticLabel: 'Photo ${i + 1} sur ${urls.length}',
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            right: 16,
            child: GlassIconButton(
              label: 'Fermer',
              onTap: () => Navigator.of(context).pop(),
              child: const Icon(CupertinoIcons.xmark, size: 18, color: Palette.text),
            ),
          ),
        ],
      ),
    );
  }
}
