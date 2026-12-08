import 'package:flutter/material.dart';
import '../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text('MiniShop'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: const [
          Icon(Icons.shopping_cart),
          SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.local_offer, color: Colors.white),
                  SizedBox(width: 8),
                  Text(
                    '-20 % sur tous les articles cette semaine',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            const ProductCard(
              name: 'Casque audio',
              category: 'Audio',
              price: 59.90,
              icon: Icons.headphones,
            ),
            const SizedBox(height: 12),
            const ProductCard(
              name: 'Clavier sans fil',
              category: 'Informatique',
              price: 34.50,
              icon: Icons.keyboard,
            ),
            const SizedBox(height: 12),
            const ProductCard(
              name: 'Lampe de bureau',
              category: 'Maison',
              price: 22.00,
              icon: Icons.light,
            ),
          ],
        ),
      ),
    );
  }
}