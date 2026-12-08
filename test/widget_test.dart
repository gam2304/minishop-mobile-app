import 'package:flutter_test/flutter_test.dart';

import 'package:minishop/main.dart';

void main() {
  testWidgets('Home affiche le titre et ouvre un produit', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('MiniShop'), findsWidgets);

    await tester.tap(find.text('Smartphone Nova X'));
    await tester.pumpAndSettle();
    expect(find.text('Ajouter au panier'), findsOneWidget);
  });
}
