import 'package:flutter/material.dart';

import '../models/product.dart';

IconData iconForCategory(String category) {
  switch (category) {
    case 'smartphones':
      return Icons.smartphone;
    case 'laptops':
      return Icons.laptop;
    case 'mobile-accessories':
      return Icons.headphones;
    case 'furniture':
      return Icons.chair;
    case 'home-decoration':
      return Icons.light;
    case 'groceries':
      return Icons.local_grocery_store;
    default:
      return Icons.shopping_bag;
  }
}

class ProductImage extends StatelessWidget {
  final Product product;
  const ProductImage({super.key, required this.product});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8.0),
      width: double.infinity, // prend toute la largeur disponible
      decoration: BoxDecoration(
        color: Colors.teal[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        iconForCategory(product.category),
        size: 48,
        color: Colors.teal,
      ),
    );
  }
}
