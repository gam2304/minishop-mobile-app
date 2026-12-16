class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double? rating;
  final int stock;
  final String? thumbnail;
  final List<String> images; // photos de la fiche, 5 au maximum

  static const maxImages = 5;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.rating,
    this.stock = 0,
    this.thumbnail,
    this.images = const [],
  });

  // photos à afficher (5 max) : la galerie, sinon la miniature seule
  List<String> get gallery => images.isNotEmpty
      ? images.take(maxImages).toList()
      : [if (thumbnail != null) thumbnail!];

  bool get inStock => stock > 0;
  String get formattedPrice => '${price.toStringAsFixed(2)} DT';

  // Promo de la semaine : -20 % sur tous les articles
  static const discountRate = 0.20;
  double get discountedPrice => price * (1 - discountRate);
  String get formattedDiscountedPrice => '${discountedPrice.toStringAsFixed(2)} DT';

  // Factory constructor to create a Product from API JSON
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: json['thumbnail'] as String?,
      images: [
        for (final url in (json['images'] as List?)?.take(maxImages) ?? const [])
          url as String,
      ],
    );
  }

  // Convert Product to JSON if needed
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'rating': rating,
      'stock': stock,
      'thumbnail': thumbnail,
      'images': images,
    };
  }
}