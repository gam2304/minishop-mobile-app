import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:minishop/screens/product_detail_screen.dart';

import '../data/products_data.dart';
import '../utils/catalog_utils.dart';
import '../widgets/pressable.dart';
import '../widgets/product_tile.dart';

// 'mobile-accessories' -> 'Mobile accessories'
String categoryLabel(String c) {
  final s = c.replaceAll('-', ' ');
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedCategory; // null = toutes les catégories

  Widget _pill(String label, String? value) {
    final scheme = Theme.of(context).colorScheme;
    final selected = selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Pressable(
          pressedScale: 0.94,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => selectedCategory = value);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? scheme.onSurface : scheme.surface,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? scheme.surface : scheme.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = selectedCategory;
    final visibleProducts = category == null
        ? products
        : byCategory(products, category);
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Grand titre iOS : se réduit au défilement, barre translucide floutée
          CupertinoSliverNavigationBar(
            largeTitle: const Text('MiniShop'),
            backgroundColor: background.withValues(alpha: 0.8),
            border: null,
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {},
              child: const Icon(CupertinoIcons.bag, semanticLabel: 'Panier'),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                children: [
                  _pill('Tous', null),
                  for (final c in categories(products)) _pill(categoryLabel(c), c),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            sliver: SliverGrid.builder(
              itemCount: visibleProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // deux colonnes
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.68, // case plus haute que large
              ),
              itemBuilder: (context, index) {
                final product = visibleProducts[index];
                return ProductTile(
                  product: product,
                  onTap: () {
                    // CupertinoPageRoute : glisser depuis le bord pour revenir, suivi 1:1 du doigt
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                        builder: (context) =>
                            ProductDetailScreen(product: product),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Bannière promo (extraite en widget pour pouvoir écrire const PromoBanner())
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(CupertinoIcons.tag_fill, color: scheme.onPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '-20 % sur tous les articles cette semaine',
              style: TextStyle(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
