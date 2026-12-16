import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/shop_state.dart';
import '../models/user.dart';
import '../theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/pressable.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_tile.dart';
import 'auth_screen.dart';
import 'order_history_screen.dart';
import 'product_detail_screen.dart';

// 'Amine Gam' -> 'AG' ; un seul mot -> sa première lettre
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return words.take(2).map((w) => w[0].toUpperCase()).join();
}

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _push(BuildContext context, String title, Widget page) {
    Navigator.of(context).push(CupertinoPageRoute(title: title, builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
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
            child: ValueListenableBuilder<UserModel?>(
              valueListenable: currentUser,
              builder: (context, user, _) => Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: user == null
                        ? _GuestCard(onSignIn: () => _push(context, 'Connexion', const AuthScreen()))
                        : _ProfileHeader(user: user),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _GlassTile(
                              icon: CupertinoIcons.bag_fill,
                              title: 'Commandes',
                              subtitle: 'Historique et suivi',
                              onTap: () => _push(context, 'Commandes', const OrderHistoryScreen()),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ValueListenableBuilder<Set<int>>(
                              valueListenable: favorites,
                              builder: (context, favs, _) => _GlassTile(
                                icon: CupertinoIcons.heart_fill,
                                title: 'Favoris',
                                subtitle: favs.isEmpty
                                    ? 'Aucun pour le moment'
                                    : '${favs.length} article${favs.length > 1 ? 's' : ''}',
                                onTap: () => _push(context, 'Favoris', const FavoritesScreen()),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // action destructive : seule, en dernier, centrée (convention iOS)
                  if (user != null) ...[
                    const SizedBox(height: 12),
                    deckSection(
                      children: [
                        CupertinoButton(
                          onPressed: () {
                            currentUser.value = null;
                            favorites.value = {}; // les favoris suivent le compte
                            showToast(context, 'Déconnecté');
                          },
                          child: const Text(
                            'Se déconnecter',
                            style: TextStyle(color: Palette.coral, fontSize: 17),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Version 1.0.0',
                    style: TextStyle(color: Palette.muted, fontSize: 13),
                  ),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  final VoidCallback onSignIn;

  const _GuestCard({required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    return LiquidGlass(
      radius: 24,
      shadow: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connectez-vous', style: display(24, weight: 720, color: Palette.text)),
            const SizedBox(height: 6),
            Text(
              'Retrouvez vos commandes et gardez vos favoris sur votre compte.',
              style: TextStyle(
                color: Palette.text.withValues(alpha: 0.85),
                fontSize: 15,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: 'Se connecter',
              icon: CupertinoIcons.person_fill,
              onTap: onSignIn,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final UserModel user;

  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LiquidGlass(
          radius: 44,
          child: SizedBox.square(
            dimension: 88,
            child: Center(
              child: Text(
                initialsOf(user.name),
                style: display(32, weight: 720, color: Palette.brass),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          textAlign: TextAlign.center,
          style: display(24, weight: 720, color: Palette.text),
        ),
        const SizedBox(height: 2),
        Text(user.email, style: const TextStyle(color: Palette.muted, fontSize: 15)),
      ],
    );
  }
}

// Tuile en verre : pastille d'icône sobre, titre, sous-titre
class _GlassTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _GlassTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: LiquidGlass(
          radius: 20,
          shadow: false,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: Palette.brass),
                ),
                const SizedBox(height: 12),
                Text(title, style: display(17, weight: 650, color: Palette.text)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: Palette.muted, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: ValueListenableBuilder<Set<int>>(
        valueListenable: favorites,
        builder: (context, favs, _) {
          final items = [for (final id in favs) productById(id)];
          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('Favoris'),
                previousPageTitle: 'Compte',
                backgroundColor: background.withValues(alpha: 0.8),
                border: null,
              ),
              if (items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Touchez le cœur d\'un produit pour le retrouver ici.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 17, color: Palette.muted),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, MediaQuery.paddingOf(context).bottom + 24),
                  sliver: SliverGrid.builder(
                    gridDelegate: productGridDelegate(context),
                    itemCount: items.length,
                    itemBuilder: (context, i) => ProductTile(
                      product: items[i],
                      onTap: () => openProduct(context, items[i], from: 'Favoris'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
