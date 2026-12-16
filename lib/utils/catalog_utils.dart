import '../models/product.dart';

// Garde seulement les produits de la catégorie demandée
List<Product> byCategory(List<Product> products, String category) {
  List<Product> resultat = [];
  for (final p in products) {
    if (p.category == category) {
      resultat.add(p);
    }
  }
return resultat;
}

// Additionne les prix, puis divise par le nombre de produits
double averagePrice(List<Product> products) {
  if (products.isEmpty) return 0;
  double total = 0;
  for (final p in products) {
    total += p.price;
  }
  return total / products.length;
}

//le produit le moins cher, ou null si la liste est vide.
Product? cheapest(List<Product> products) {
  if (products.isEmpty) return null;
  Product cheapest = products[0];
  for (final p in products) {
    if (p.price < cheapest.price) {
      cheapest = p;
    }
  }
  return cheapest;
}

//la liste des catégories, sans doublon.
List<String> categories(List<Product> products) {
  Set<String> cats = {};
  for (final p in products) {
    cats.add(p.category);
  }
  return cats.toList();
}

const _categoryLabels = {
  'smartphones': 'Smartphones',
  'laptops': 'Ordinateurs',
  'mobile-accessories': 'Accessoires',
  'furniture': 'Mobilier',
  'home-decoration': 'Décoration',
  'groceries': 'Épicerie',
  'smartwatches': 'Montres',
};

// 'laptops' -> 'Ordinateurs' ; catégorie inconnue : 'new-thing' -> 'New thing'
String categoryLabel(String c) {
  final known = _categoryLabels[c];
  if (known != null) return known;
  final s = c.replaceAll('-', ' ');
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// Recherche locale : titre ou catégorie (code ou libellé), sans casse
List<Product> searchLocal(List<Product> products, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return List.of(products);
  return [
    for (final p in products)
      if (p.title.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          categoryLabel(p.category).toLowerCase().contains(q))
        p,
  ];
}
