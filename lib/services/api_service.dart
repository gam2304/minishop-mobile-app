import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/order.dart';
import '../models/product.dart';
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  // --- Auth APIs ---

  static Future<UserModel> register(String name, String email, String password) async {
    final uri = Uri.parse('$baseUrl/auth/register');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == 201) {
      return UserModel.fromJson(data);
    } else {
      throw Exception(data['detail'] ?? "Erreur lors de l'inscription");
    }
  }

  static Future<UserModel> login(String email, String password) async {
    final uri = Uri.parse('$baseUrl/auth/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode == 200) {
      return UserModel.fromJson(data);
    } else {
      throw Exception(data['detail'] ?? 'Email ou mot de passe incorrect');
    }
  }

  // --- Products APIs ---

  static Future<List<Product>> fetchProducts({String? category, String? query}) async {
    final queryParams = <String, String>{};
    if (category != null && category.isNotEmpty) {
      queryParams['category'] = category;
    }
    if (query != null && query.trim().isNotEmpty) {
      queryParams['q'] = query.trim();
    }

    final baseUri = Uri.parse('$baseUrl/products');
    final uri = queryParams.isEmpty
        ? baseUri
        : baseUri.replace(queryParameters: queryParams);

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Impossible de contacter le backend: $e');
    }
  }

  // --- Orders APIs ---

  static Future<Map<String, dynamic>> createOrder(Map<int, int> cartItems, {int? userId}) async {
    final uri = Uri.parse('$baseUrl/orders');

    final payload = {
      'user_id': userId,
      'items': cartItems.entries
          .map((e) => {'product_id': e.key, 'quantity': e.value})
          .toList(),
    };

    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode == 201) {
        return data;
      } else {
        final errorMsg = data['detail'] ?? 'Erreur lors de la commande';
        throw Exception(errorMsg);
      }
    } catch (e) {
      rethrow;
    }
  }

  static Future<List<OrderModel>> fetchOrders({int? userId}) async {
    final uri = userId == null
        ? Uri.parse('$baseUrl/orders')
        : Uri.parse('$baseUrl/orders?user_id=$userId');

    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((item) => OrderModel.fromJson(item)).toList();
      } else {
        throw Exception('Erreur serveur (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Impossible de récupérer les commandes: $e');
    }
  }

  // --- Favorites APIs ---

  static Future<Set<int>> fetchFavorites(int userId) async {
    final uri = Uri.parse('$baseUrl/favorites?user_id=$userId');
    try {
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((id) => id as int).toSet();
      }
      return {};
    } catch (e) {
      return {};
    }
  }

  static Future<bool> toggleFavoriteApi(int userId, int productId) async {
    final uri = Uri.parse('$baseUrl/favorites/toggle');
    try {
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'user_id': userId, 'product_id': productId}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        return data['favorited'] as bool;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}