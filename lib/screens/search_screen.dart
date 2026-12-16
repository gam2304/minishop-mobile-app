import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

import '../data/products_data.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../utils/catalog_utils.dart';
import '../widgets/product_row.dart';
import '../widgets/search_skeleton.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  List<Product> _results = [];
  bool _isLoading = true;
  bool _loadedOnce = false; // après la 1re réponse, on garde les résultats affichés pendant la frappe
  int _request =
      0; // seule la dernière requête a le droit d'afficher son résultat
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    // Load all products initially
    _searchProducts('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    // les résultats précédents restent affichés : pas de clignotement à chaque touche
    setState(() {
      _query = value;
      _isLoading = true;
    });
    // Wait 300ms after user stops typing before calling the backend (prevents spamming the API)
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchProducts(value);
    });
  }

  Future<void> _searchProducts(String query) async {
    final request = ++_request;
    List<Product> found;
    try {
      found = await ApiService.fetchProducts(query: query);
    } catch (_) {
      // serveur injoignable : on cherche dans le catalogue déjà chargé
      found = searchLocal(products, query);
    }
    if (!mounted || request != _request)
      return; // une frappe plus récente a gagné
    setState(() {
      _results = found;
      _isLoading = false;
      _loadedOnce = true;
    });
  }

  // squelette -> résultats : fondu court, même emplacement de sliver donc même switcher
  Widget _fade(Widget child) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 150),
    switchInCurve: const Cubic(0.23, 1, 0.32, 1),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Rechercher'),
            backgroundColor: background.withValues(alpha: 0.8),
            border: null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: CupertinoSearchTextField(
                placeholder: 'Produits, catégories…',
                backgroundColor: Palette.raised,
                onChanged: _onSearchChanged,
              ),
            ),
          ),
          if (_isLoading && !_loadedOnce)
            SliverToBoxAdapter(
              child: _fade(const SearchSkeleton(key: ValueKey('skeleton'))),
            )
          else if (_results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.search, size: 44, color: secondary),
                    const SizedBox(height: 12),
                    Text(
                      'Aucun résultat pour « ${_query.trim()} »',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Vérifiez l\'orthographe ou essayez un autre mot.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: secondary),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: _fade(
                KeyedSubtree(
                  key: const ValueKey('results'),
                  child: deckSection(
                    header: Text(
                      _query.trim().isEmpty
                          ? 'TOUS LES PRODUITS (${_results.length})'
                          : '${_results.length} RÉSULTAT${_results.length > 1 ? 'S' : ''}',
                    ),
                    children: [
                      for (final p in _results)
                        ProductRow(
                          product: p,
                          onTap: () =>
                              openProduct(context, p, from: 'Rechercher'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 16),
          ),
        ],
      ),
    );
  }
}
