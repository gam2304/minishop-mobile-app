import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/shop_state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_row.dart';
import 'main_shell.dart';
import 'product_detail_screen.dart';

// Icône façon Réglages iOS : pictogramme blanc sur carré arrondi coloré.
Widget _settingsIcon(IconData icon, Color color) => Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(7)),
      child: Icon(icon, color: Colors.white, size: 18),
    );

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Compte'),
            backgroundColor: background.withValues(alpha: 0.8),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                CupertinoListSection.insetGrouped(
                  children: [
                    CupertinoListTile(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      leadingSize: 60,
                      leading: CircleAvatar(
                        radius: 30,
                        backgroundColor: scheme.primary.withValues(alpha: 0.12),
                        child: Icon(CupertinoIcons.person_fill, size: 30, color: scheme.primary),
                      ),
                      title: const Text('Invité',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3)),
                      subtitle: const Text('Aucun compte connecté'),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  children: [
                    ValueListenableBuilder<Set<int>>(
                      valueListenable: favorites,
                      builder: (context, favs, _) => CupertinoListTile(
                        leading: _settingsIcon(CupertinoIcons.heart_fill, const Color(0xFFFF375F)),
                        title: const Text('Favoris'),
                        additionalInfo: Text('${favs.length}'),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () => Navigator.of(context).push(
                          CupertinoPageRoute(title: 'Favoris', builder: (_) => const FavoritesScreen()),
                        ),
                      ),
                    ),
                    ValueListenableBuilder<Map<int, int>>(
                      valueListenable: cart,
                      builder: (context, _, _) => CupertinoListTile(
                        leading: _settingsIcon(CupertinoIcons.cart_fill, scheme.primary),
                        title: const Text('Panier'),
                        additionalInfo: Text('$cartCount'),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () => tabController.index = cartTab,
                      ),
                    ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  children: [
                    CupertinoListTile(
                      leading: _settingsIcon(CupertinoIcons.info, const Color(0xFF8E8E93)),
                      title: const Text('Version'),
                      additionalInfo: const Text('1.0.0'),
                    ),
                  ],
                ),
                SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: ValueListenableBuilder<Set<int>>(
        valueListenable: favorites,
        builder: (context, favs, _) => CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('Favoris'),
              previousPageTitle: 'Compte',
              backgroundColor: background.withValues(alpha: 0.8),
              border: null,
            ),
            if (favs.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'Touchez le cœur d\'un produit pour le retrouver ici.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 17, color: secondary),
                    ),
                  ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  children: [
                    for (final id in favs)
                      ProductRow(
                        product: productById(id),
                        onTap: () => openProduct(context, productById(id), from: 'Favoris'),
                        trailing: FavoriteButton(productId: id),
                      ),
                  ],
                ),
              ),
            SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 16)),
          ],
        ),
      ),
    );
  }
}
