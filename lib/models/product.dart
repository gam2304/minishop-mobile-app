class Product {

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double? rating;
  final int stock;
  final String? thumbnail;


  const Product ({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.rating,
    this.stock=0,
    this.thumbnail
  });
  bool get inStock => stock > 0; 
  String get formattedPrice => '${price.toStringAsFixed(2)} DT'; 

  // Promo de la semaine : -20 % sur tous les articles
  static const discountRate = 0.20;
  double get discountedPrice => price * (1 - discountRate);
  String get formattedDiscountedPrice => '${discountedPrice.toStringAsFixed(2)} DT';
}