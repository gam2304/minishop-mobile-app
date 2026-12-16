import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:minishop/data/shop_state.dart';
import 'package:minishop/main.dart';
import 'package:minishop/screens/account_screen.dart';
import 'package:minishop/data/products_data.dart';
import 'package:minishop/models/product.dart';
import 'package:minishop/utils/catalog_utils.dart';
import 'package:minishop/widgets/promo_banner.dart';

void main() {
  testWidgets('favori partagé, panier compté, recherche filtre', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // taille iPhone
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.text('Catalogue'), findsWidgets);

    // favori sur la grille -> visible sur la page détail
    await tester.tap(find.byIcon(CupertinoIcons.heart).first);
    await tester.pumpAndSettle();
    expect(favorites.value, {1});

    await tester.tap(find.text('Apple iPhone 13 Pro'));
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.heart_fill), findsOneWidget);
    // prix barré + prix remisé de 20 %
    expect(find.text('899.00 DT'), findsOneWidget);
    expect(find.text('719.20 DT'), findsOneWidget);

    // deux ajouts -> pastille "2"
    await tester.tap(find.textContaining('Ajouter ·'));
    await tester.pump();
    await tester.tap(find.textContaining('Ajouter ·'));
    await tester.pumpAndSettle();
    expect(cartCount, 2);
    expect(find.text('2'), findsOneWidget);

    // le bouton panier de la fiche ouvre l'onglet Panier
    await tester.tap(find.byKey(const ValueKey('detail-cart')));
    await tester.pumpAndSettle();
    expect(find.text('Commander · 2 articles'), findsOneWidget);
    expect(find.text('1438.40 DT'), findsNWidgets(3)); // 2 × 899 × 0,8 : ligne, sous-total, total

    // onglet Rechercher
    await tester.tap(find.text('Rechercher'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoSearchTextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Aucun résultat'), findsOneWidget);
  });

  test('quantité bornée par le stock', () {
    final p = productById(3);
    cart.value = {};
    expect(setQuantity(p, p.stock + 5), isFalse);
    expect(cart.value[p.id], p.stock);
    setQuantity(p, 0);
    expect(cart.value.containsKey(p.id), isFalse);
  });

  test('galerie : 5 photos max, miniature en secours', () {
    final p = Product.fromJson({
      'id': 99, 'title': 't', 'description': 'd', 'category': 'c', 'price': 1,
      'thumbnail': 'thumb', 'images': [for (var i = 0; i < 8; i++) 'img$i'],
    });
    expect(p.gallery.length, Product.maxImages);
    expect(const Product(id: 1, title: 't', description: 'd', category: 'c',
        price: 1, thumbnail: 'thumb').gallery, ['thumb']);
    expect(Product(id: 1, title: 't', description: 'd', category: 'c',
        price: 1, images: List.filled(6, 'x')).gallery.length, Product.maxImages);
  });

  test('recherche locale : titre ou libellé français, sans casse', () {
    expect(categoryLabel('laptops'), 'Ordinateurs');
    expect(categoryLabel('new-thing'), 'New thing');
    expect(searchLocal(products, 'IPHONE').map((p) => p.id), containsAll([1, 9]));
    expect(searchLocal(products, 'ordinateur').every((p) => p.category == 'laptops'), isTrue);
    expect(searchLocal(products, 'zzz'), isEmpty);
    expect(searchLocal(products, '  ').length, products.length);
  });

  test('fin de promo : dimanche soir', () {
    expect(promoEndLabel(DateTime(2026, 12, 16)), "Jusqu'à dimanche"); // mercredi
    expect(promoEndLabel(DateTime(2026, 12, 19)), "Jusqu'à demain"); // samedi
    expect(promoEndLabel(DateTime(2026, 12, 20)), 'Dernier jour'); // dimanche
  });

  test('initiales du profil', () {
    expect(initialsOf('amine gam'), 'AG');
    expect(initialsOf('  Sara  '), 'S');
    expect(initialsOf('Jean Paul Marie'), 'JP');
  });
}
