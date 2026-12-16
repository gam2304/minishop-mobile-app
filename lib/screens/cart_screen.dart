import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/shop_state.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../widgets/primary_button.dart';
import '../widgets/product_row.dart';
import 'main_shell.dart';
import 'product_detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _isCheckingOut = false;

  void _remove(BuildContext context, Product p, int qty) {
    setQuantity(p, 0);
    showToast(
      context,
      '${p.title} retiré',
      icon: CupertinoIcons.trash_fill,
      action: SnackBarAction(label: 'Annuler', onPressed: () => setQuantity(p, qty)),
    );
  }

  // Sends the order to FastAPI / PostgreSQL
  Future<void> _handleCheckout(BuildContext context) async {
    if (_isCheckingOut) return;

    setState(() => _isCheckingOut = true);
    HapticFeedback.mediumImpact();

    try {
      print('--- 1. Sending order to backend: ${cart.value} ---');
      final orderResult = await ApiService.createOrder(
        cart.value,
        userId: currentUser.value?.id,
      );
      print('--- 2. Order created successfully: $orderResult ---');

      // Clear the cart on phone
      cart.value = {};

      if (context.mounted) {
        final orderId = orderResult['id'];
        final totalPaid = orderResult['total_amount'];
        showToast(
          context,
          'Commande #$orderId validée ($totalPaid DT) !',
          icon: CupertinoIcons.checkmark_seal_fill,
        );
      }
    } catch (e) {
      print('--- 3. Checkout Error: $e ---');
      HapticFeedback.heavyImpact();
      if (context.mounted) {
        showToast(
          context,
          e.toString().replaceAll('Exception: ', ''),
          icon: CupertinoIcons.exclamationmark_circle_fill,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: ValueListenableBuilder<Map<int, int>>(
        valueListenable: cart,
        builder: (context, items, _) => CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              largeTitle: const Text('Panier'),
              backgroundColor: background.withValues(alpha: 0.8),
              border: null,
            ),
            if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(32, 32, 32, bottom + 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(CupertinoIcons.cart, size: 56, color: scheme.onSurfaceVariant),
                      const SizedBox(height: 12),
                      const Text(
                        'Votre panier est vide',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 4),
                      Text('Les articles ajoutés apparaîtront ici.', style: TextStyle(color: scheme.onSurfaceVariant)),
                      CupertinoButton(
                        onPressed: () => tabController.index = 0,
                        child: const Text('Parcourir le catalogue'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  footer: const Text('Glissez vers la gauche pour retirer un article.'),
                  children: [
                    for (final e in items.entries)
                      _CartLine(
                        product: productById(e.key),
                        qty: e.value,
                        onRemove: (p, q) => _remove(context, p, q),
                      ),
                  ],
                ),
              ),
              SliverToBoxAdapter(
                child: CupertinoListSection.insetGrouped(
                  children: [
                    _SummaryRow('Sous-total', '${cartTotal.toStringAsFixed(2)} DT'),
                    const _SummaryRow('Livraison', 'Gratuite'),
                    _SummaryRow('Total', '${cartTotal.toStringAsFixed(2)} DT', bold: true),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, bottom + 24),
                sliver: SliverToBoxAdapter(
                  child: PrimaryButton(
                    label: _isCheckingOut
                        ? 'Envoi en cours...'
                        : 'Commander · $cartCount article${cartCount > 1 ? 's' : ''}',
                    icon: _isCheckingOut ? CupertinoIcons.arrow_2_circlepath : CupertinoIcons.bag_fill,
                    onTap: _isCheckingOut ? null : () => _handleCheckout(context),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  final Product product;
  final int qty;
  final void Function(Product, int) onRemove;

  const _CartLine({required this.product, required this.qty, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(product, qty),
      background: Container(
        color: const Color(0xFFFF3B30),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(CupertinoIcons.trash, color: Colors.white),
      ),
      child: ProductRow(
        product: product,
        onTap: () => openProduct(context, product, from: 'Panier'),
        subtitle: Text(
          '${(product.discountedPrice * qty).toStringAsFixed(2)} DT',
          style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w500),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepButton(
              icon: qty == 1 ? CupertinoIcons.trash : CupertinoIcons.minus,
              label: qty == 1 ? 'Retirer' : 'Diminuer',
              onTap: () => qty == 1 ? onRemove(product, qty) : setQuantity(product, qty - 1),
            ),
            SizedBox(
              width: 28,
              child: Text('$qty',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            ),
            _StepButton(
              icon: CupertinoIcons.plus,
              label: 'Augmenter',
              onTap: qty < product.stock ? () => setQuantity(product, qty + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _StepButton({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(36),
        onPressed: onTap == null
            ? null
            : () {
          HapticFeedback.selectionClick();
          onTap!();
        },
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const _SummaryRow(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400, fontSize: 17);
    return CupertinoListTile(
      title: Text(label, style: style),
      trailing: Text(value, style: style),
    );
  }
}