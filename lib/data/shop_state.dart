import 'package:flutter/foundation.dart';

import '../models/product.dart';
import 'products_data.dart';

// État partagé de l'app : un seul endroit, lu par tous les onglets.
// shortcut: état global en mémoire (perdu au redémarrage), passer à provider/riverpod si l'app grandit.
final favorites = ValueNotifier<Set<int>>({});

// panier : id produit -> quantité
final cart = ValueNotifier<Map<int, int>>({});

int get cartCount => cart.value.values.fold(0, (a, b) => a + b);

double get cartTotal => cart.value.entries
    .fold(0, (sum, e) => sum + productById(e.key).discountedPrice * e.value);

Product productById(int id) => products.firstWhere((p) => p.id == id);

void toggleFavorite(int productId) {
  final next = {...favorites.value};
  if (!next.remove(productId)) next.add(productId);
  favorites.value = next;
}

// Quantité bornée par le stock ; 0 retire la ligne. Renvoie false si bloqué par le stock.
bool setQuantity(Product p, int qty) {
  final clamped = qty.clamp(0, p.stock);
  final next = {...cart.value};
  if (clamped == 0) {
    next.remove(p.id);
  } else {
    next[p.id] = clamped;
  }
  cart.value = next;
  return clamped == qty;
}

bool addToCart(Product p) => setQuantity(p, (cart.value[p.id] ?? 0) + 1);
