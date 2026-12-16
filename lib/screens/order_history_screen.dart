import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/api_service.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<OrderModel> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final fetched = await ApiService.fetchOrders();
      if (!mounted) return;
      setState(() {
        _orders = fetched;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  String _formatDate(DateTime d) {
    final pad = (int n) => n.toString().padLeft(2, '0');
    return '${pad(d.day)}/${pad(d.month)}/${d.year} à ${pad(d.hour)}:${pad(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).scaffoldBackgroundColor;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('Mes commandes'),
              previousPageTitle: 'Compte',
              backgroundColor: background.withValues(alpha: 0.8),
              border: null,
            ),
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CupertinoActivityIndicator(radius: 14)),
              )
            else if (_errorMessage != null)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(CupertinoIcons.exclamationmark_circle, size: 48, color: scheme.error),
                        const SizedBox(height: 12),
                        Text('Erreur', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: scheme.error)),
                        const SizedBox(height: 6),
                        Text(_errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 16),
                        CupertinoButton.filled(
                          onPressed: () {
                            setState(() => _isLoading = true);
                            _loadOrders();
                          },
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_orders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(CupertinoIcons.bag, size: 56, color: scheme.onSurfaceVariant),
                          const SizedBox(height: 12),
                          const Text(
                            'Aucune commande',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Vos achats passés apparaîtront ici.',
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: CupertinoListSection.insetGrouped(
                    header: Text('${_orders.length} COMMANDE${_orders.length > 1 ? 'S' : ''} PASSÉE${_orders.length > 1 ? 'S' : ''}'),
                    children: [
                      for (final o in _orders)
                        CupertinoListTile(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(CupertinoIcons.bag_fill, color: scheme.primary, size: 20),
                          ),
                          title: Text(
                            'Commande #${o.id}',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  o.itemsSummary,
                                  style: TextStyle(fontSize: 13, color: scheme.onSurface.withValues(alpha: 0.8)),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatDate(o.createdAt),
                                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          trailing: Text(
                            '${o.totalAmount.toStringAsFixed(2)} DT',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            SliverToBoxAdapter(
              child: SizedBox(height: MediaQuery.paddingOf(context).bottom + 24),
            ),
          ],
        ),
      ),
    );
  }
}