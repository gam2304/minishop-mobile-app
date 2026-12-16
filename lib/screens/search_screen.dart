import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/product_row.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  List<Product> _results = [];
  bool _isLoading = false;
  String? _errorMessage;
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
    // Wait 300ms after user stops typing before calling the backend (prevents spamming the API)
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _searchProducts(value);
    });
  }

  Future<void> _searchProducts(String query) async {
    setState(() {
      _query = query;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await ApiService.fetchProducts(query: query);
      if (!mounted) return;
      setState(() {
        _results = fetched;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final scheme = Theme.of(context).colorScheme;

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
                onChanged: _onSearchChanged,
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CupertinoActivityIndicator(radius: 14)),
            )
          else if (_errorMessage != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(CupertinoIcons.wifi_exclamationmark, size: 44, color: scheme.error),
                      const SizedBox(height: 12),
                      Text('Erreur de recherche', style: TextStyle(fontWeight: FontWeight.bold, color: scheme.error)),
                      const SizedBox(height: 6),
                      Text(_errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: secondary)),
                    ],
                  ),
                ),
              ),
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
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text('Vérifiez l\'orthographe ou essayez un autre mot.',
                          textAlign: TextAlign.center, style: TextStyle(color: secondary)),
                    ],
                  ),
                ),
              )
            else
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  header: Text(_query.trim().isEmpty
                      ? 'TOUS LES PRODUITS (${_results.length})'
                      : '${_results.length} RÉSULTAT${_results.length > 1 ? 'S' : ''}'),
                  children: [
                    for (final p in _results)
                      ProductRow(
                        product: p,
                        onTap: () => openProduct(context, p, from: 'Rechercher'),
                      ),
                  ],
                ),
              ),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 16)),
        ],
      ),
    );
  }
}