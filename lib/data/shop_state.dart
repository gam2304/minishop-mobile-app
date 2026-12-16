import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'products_data.dart';

// État partagé de l'app : un seul endroit, lu par tous les onglets.
final favorites = ValueNotifier<Set<int>>({});

// panier : id produit -> quantité
final cart = ValueNotifier<Map<int, int>>({});

// Utilisateur actuellement connecté (null = invité)
final currentUser = ValueNotifier<UserModel?>(null);

int get cartCount => cart.value.values.fold(0, (a, b) => a + b);

double get cartTotal => cart.value.entries
    .fold(0, (sum, e) => sum + productById(e.key).discountedPrice * e.value);

Product productById(int id) => products.firstWhere((p) => p.id == id);

// Synchronise avec PostgreSQL si l'utilisateur est connecté
void toggleFavorite(int productId) {
  final next = {...favorites.value};
  final isAdding = !next.remove(productId);
  if (isAdding) {
    next.add(productId);
  }
  favorites.value = next;

  // Sync with backend if logged in
  final user = currentUser.value;
  if (user != null) {
    ApiService.toggleFavoriteApi(user.id, productId);
  }
}

// Charge les favoris de l'utilisateur depuis PostgreSQL
Future<void> syncFavoritesForUser(int userId) async {
  try {
    final serverFavs = await ApiService.fetchFavorites(userId);
    favorites.value = serverFavs;
  } catch (_) {
    // Si hors ligne, garde les favoris actuels
  }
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