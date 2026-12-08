import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/products_data.dart';
import '../widgets/product_row.dart';
import 'home_screen.dart';
import 'product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;
    final q = query.trim().toLowerCase();
    // cherche dans le nom, la catégorie et la description
    final results = products
        .where((p) =>
            q.isEmpty ||
            p.title.toLowerCase().contains(q) ||
            categoryLabel(p.category).toLowerCase().contains(q) ||
            p.description.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));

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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: CupertinoSearchTextField(
                placeholder: 'Produits, catégories…',
                onChanged: (v) => setState(() => query = v),
              ),
            ),
          ),
          if (results.isEmpty)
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
                      'Aucun résultat pour « ${query.trim()} »',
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
                header: Text(q.isEmpty ? 'TOUS LES PRODUITS' : '${results.length} RÉSULTAT${results.length > 1 ? 'S' : ''}'),
                children: [
                  for (final p in results)
                    ProductRow(product: p, onTap: () => openProduct(context, p, from: 'Rechercher')),
                ],
              ),
            ),
          SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 16)),
        ],
      ),
    );
  }
}
