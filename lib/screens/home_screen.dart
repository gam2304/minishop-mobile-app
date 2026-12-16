import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:minishop/screens/product_detail_screen.dart';

import '../data/products_data.dart';
import '../services/api_service.dart';
import '../utils/catalog_utils.dart';
import '../widgets/pressable.dart';
import '../widgets/product_tile.dart';
import '../widgets/promo_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  String? selectedCategory; // null = toutes les catégories
  // spinner seulement si aucun produit local : sinon on affiche tout de suite
  // et l'API met à jour en arrière-plan
  bool _isLoading = products.isEmpty;
  String? _errorMessage;

  // pilote l'entrée en cascade de la grille quand la catégorie change
  late final _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  )..forward();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final fetched = await ApiService.fetchProducts();
      if (!mounted) return;
      final wasEmpty = products.isEmpty;
      setState(() {
        products.clear();
        products.addAll(fetched);
        _isLoading = false;
        _errorMessage = null;
      });
      // grille déjà visible : on met à jour sans la refaire apparaître
      if (wasEmpty) _entrance.forward(from: 0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _selectCategory(String? value) {
    if (value == selectedCategory) return;
    HapticFeedback.selectionClick();
    setState(() => selectedCategory = value);
    _entrance.forward(from: 0);
  }

  Widget _pill(String label, String? value) {
    final scheme = Theme.of(context).colorScheme;
    final selected = selectedCategory == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Pressable(
          pressedScale: 0.96,
          onTap: () => _selectCategory(value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.ease,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              // pastille choisie : laiton, comme une étiquette de prix
              color: selected ? scheme.primary : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: selected ? scheme.onPrimary : scheme.onSurface,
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

  Widget _staggered(int index, Widget child) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final start = (index * 0.12).clamp(0.0, 0.5);
    final t = CurvedAnimation(
      parent: _entrance,
      curve: Interval(start, start + 0.5, curve: const Cubic(0.23, 1, 0.32, 1)),
    );
    return AnimatedBuilder(
      animation: t,
      builder: (context, child) => Opacity(
        opacity: t.value,
        child: Transform.translate(
          offset: Offset(0, reduceMotion ? 0 : (1 - t.value) * 12),
          child: child,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final category = selectedCategory;
    final visibleProducts = category == null
        ? products
        : byCategory(products, category);
    final background = Theme.of(context).scaffoldBackgroundColor;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Catalogue'),
            backgroundColor: background.withValues(alpha: 0.8),
            border: null,
          ),
          // tirer sous le grand titre : spinner iOS
          CupertinoSliverRefreshControl(onRefresh: _loadProducts),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(child: CupertinoActivityIndicator(radius: 14)),
            )
          else if (_errorMessage != null && products.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.wifi_exclamationmark,
                        size: 48,
                        color: scheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Erreur de connexion',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: scheme.error,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 16),
                      CupertinoButton.filled(
                        onPressed: () {
                          setState(() => _isLoading = true);
                          _loadProducts();
                        },
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                  children: [
                    _pill('Tous', null),
                    for (final c in categories(products))
                      _pill(categoryLabel(c), c),
                  ],
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(child: PromoBanner()),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                16,
                14,
                16,
                MediaQuery.paddingOf(context).bottom + 24,
              ),
              sliver: SliverGrid.builder(
                itemCount: visibleProducts.length,
                gridDelegate: productGridDelegate(context),
                itemBuilder: (context, index) {
                  final product = visibleProducts[index];
                  return _staggered(
                    index,
                    ProductTile(
                      product: product,
                      onTap: () =>
                          openProduct(context, product, from: 'Catalogue'),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
