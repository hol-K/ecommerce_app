import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:ecommerce_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ajouter un produit au panier depuis le catalogue',
      (tester) async {
    await tester.pumpWidget(const _TestApp());
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Catalogue'), findsOneWidget);
    expect(find.byIcon(Icons.add_shopping_cart), findsWidgets);

    await tester.tap(find.byIcon(Icons.add_shopping_cart).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('ajouté au panier'), findsOneWidget);

    await tester.tap(find.text('Panier'));
    await tester.pumpAndSettle();

    expect(find.text('Mon panier'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Passer la commande'), findsOneWidget);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp();

  @override
  Widget build(BuildContext context) {
    return const MyApp();
  }
}
