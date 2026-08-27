import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app/models/product.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';

const _sample = Product(
  id: 1,
  name: 'Produit test',
  description: 'Description',
  price: 1000,
  category: 'Test',
  imageUrl: 'https://example.com/image.png',
  rating: 4.5,
  stock: 5,
);

void main() {
  group('CartNotifier', () {
    test('adding a new product creates a cart line with quantity 1', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(cartProvider.notifier).add(_sample);

      final cart = container.read(cartProvider);
      expect(cart.length, 1);
      expect(cart.first.quantity, 1);
    });

    test('adding the same product twice increments quantity instead of duplicating', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(_sample);
      notifier.add(_sample);

      final cart = container.read(cartProvider);
      expect(cart.length, 1);
      expect(cart.first.quantity, 2);
    });

    test('decrementing below 1 removes the item from the cart', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(_sample);
      notifier.decrementQuantity(_sample.id);

      expect(container.read(cartProvider), isEmpty);
    });

    test('cartTotalProvider reflects price * quantity across items', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(cartProvider.notifier);
      notifier.add(_sample);
      notifier.incrementQuantity(_sample.id);
      notifier.incrementQuantity(_sample.id);

      expect(container.read(cartTotalProvider), 3000);
      expect(container.read(cartItemCountProvider), 3);
    });
  });
}
