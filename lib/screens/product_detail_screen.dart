import 'package:flutter/material.dart';

import '../models/product.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';
import '../widgets/rating_stars.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.title),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: const [FavoriteButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(height: 250, child: ProductImage(product: product)),
          const SizedBox(height: 16),
          Text(
            product.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                product.formattedPrice,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const Spacer(), // pousse les étoiles à droite
              RatingStars(rating: product.rating),
            ],
          ),
          const SizedBox(height: 8),
          // Align : sinon la ListView étire la puce sur toute la largeur
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              label: Text(product.inStock ? 'En stock' : 'Rupture de stock'),
              backgroundColor: product.inStock
                  ? Colors.green[100]
                  : Colors.red[100],
            ),
          ),
          const SizedBox(height: 16),
          Text(product.description, style: const TextStyle(fontSize: 16)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.add_shopping_cart),
            label: const Text('Ajouter au panier'),
            onPressed: product.inStock
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.title} ajouté au panier'),
                      ),
                    );
                  }
                : null, // null : le bouton est grisé
          ),
        ),
      ),
    );
  }
}
