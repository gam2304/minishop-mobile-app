import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:minishop/data/shop_state.dart';
import 'package:minishop/main.dart';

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

    await tester.tap(find.text('Smartphone Nova X'));
    await tester.pumpAndSettle();
    expect(find.byIcon(CupertinoIcons.heart_fill), findsOneWidget);
    // prix barré + prix remisé de 20 %
    expect(find.text('899.00 DT'), findsOneWidget);
    expect(find.text('719.20 DT'), findsOneWidget);

    // deux ajouts -> pastille "2"
    await tester.tap(find.text('Ajouter au panier'));
    await tester.pump();
    await tester.tap(find.text('Ajouter au panier'));
    await tester.pumpAndSettle();
    expect(cartCount, 2);
    expect(find.text('2'), findsOneWidget);

    // le bouton panier de la fiche ouvre l'onglet Panier
    await tester.tap(find.byType(CupertinoButton).last);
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
}
