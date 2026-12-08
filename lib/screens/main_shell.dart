import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../widgets/cart_button.dart';
import '../widgets/glass_tab_bar.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';

// Onglet actif, partagé pour pouvoir sauter vers le panier depuis n'importe où.
final tabController = CupertinoTabController();
final _navigatorKeys = List.generate(4, (_) => GlobalKey<NavigatorState>());

const cartTab = 2;

// Ferme les pages ouvertes par-dessus les onglets, puis affiche le panier.
void showCartTab(BuildContext context) {
  Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
  tabController.index = cartTab;
}

const _items = [
  GlassTabItem(
    label: 'Catalogue',
    icon: Icon(CupertinoIcons.square_grid_2x2),
    activeIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
  ),
  GlassTabItem(
    label: 'Rechercher',
    icon: Icon(CupertinoIcons.search),
    activeIcon: Icon(CupertinoIcons.search),
  ),
  GlassTabItem(label: 'Panier', icon: CartIcon(), activeIcon: CartIcon(filled: true)),
  GlassTabItem(
    label: 'Compte',
    icon: Icon(CupertinoIcons.person_crop_circle),
    activeIcon: Icon(CupertinoIcons.person_crop_circle_fill),
  ),
];

// Onglets + barre flottante en verre. Chaque onglet a sa propre pile de navigation
// et garde sa position quand on change d'onglet.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _visited = <int>{tabController.index}; // onglets construits à la première visite

  @override
  void initState() {
    super.initState();
    tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    tabController.removeListener(_onTabChanged);
    super.dispose();
  }

  void _onTabChanged() => setState(() => _visited.add(tabController.index));

  void _select(int index) {
    // re-toucher l'onglet actif revient à sa racine (comportement iOS)
    if (index == tabController.index) {
      _navigatorKeys[index].currentState?.popUntil((r) => r.isFirst);
    }
    tabController.index = index;
  }

  Widget _page(int index) => switch (index) {
        0 => const HomeScreen(),
        1 => const SearchScreen(),
        2 => const CartScreen(),
        _ => const AccountScreen(),
      };

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final current = tabController.index;
    final barBottom = math.max(12.0, mq.padding.bottom);
    final width = (mq.size.width - 40).clamp(0.0, 420.0);
    // le contenu défile sous la barre ; ce padding garde le dernier élément
    // (et les messages flottants) au-dessus d'elle
    final contentBottom = barBottom + GlassTabBar.height + 12;

    // Material et non Scaffold : les messages flottants doivent s'afficher
    // dans le Scaffold de l'onglet (padding ajusté), pas sous la barre
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(bottom: contentBottom),
              viewPadding: mq.viewPadding.copyWith(bottom: contentBottom),
            ),
            child: Stack(
              children: [
                for (var i = 0; i < _items.length; i++)
                  if (_visited.contains(i))
                    Offstage(
                      key: ValueKey(i), // garde chaque onglet attaché à son élément quand un autre est ajouté
                      offstage: i != current,
                      child: TickerMode(
                        enabled: i == current,
                        child: HeroMode(
                          enabled: i == current,
                          child: CupertinoTabView(
                            navigatorKey: _navigatorKeys[i],
                            builder: (_) => _page(i),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          Positioned(
            left: (mq.size.width - width) / 2,
            width: width,
            bottom: barBottom,
            child: GlassTabBar(index: current, items: _items, onSelect: _select),
          ),
        ],
      ),
    );
  }
}
