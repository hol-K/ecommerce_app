import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// PROVIDER 4 — StateNotifierProvider: the shopping cart.
// ignore: unintended_html_in_doc_comment
/// State is an immutable List<CartItem>; every mutation creates a new
/// list rather than mutating in place, so Riverpod's identity-based
/// change detection (and widget rebuilds) stay predictable.
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void add(Product product) {
    final index = state.indexWhere((item) => item.product.id == product.id);
    if (index == -1) {
      state = [...state, CartItem(product: product, quantity: 1)];
    } else {
      state = [
        for (final item in state)
          if (item.product.id == product.id)
            item.copyWith(quantity: item.quantity + 1)
          else
            item,
      ];
    }
  }

  void remove(int productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  void incrementQuantity(int productId) {
    state = [
      for (final item in state)
        if (item.product.id == productId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item,
    ];
  }

  void decrementQuantity(int productId) {
    final index = state.indexWhere((item) => item.product.id == productId);
    if (index == -1) return;
    final item = state[index];
    if (item.quantity <= 1) {
      remove(productId);
    } else {
      state = [
        for (final it in state)
          if (it.product.id == productId)
            it.copyWith(quantity: it.quantity - 1)
          else
            it,
      ];
    }
  }

  void clear() => state = [];
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

/// Derived provider: running total, recomputed whenever the cart changes.
final cartTotalProvider = Provider<double>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0.0, (sum, item) => sum + item.subtotal);
});

/// Derived provider: total item count, used for the cart badge.
final cartItemCountProvider = Provider<int>((ref) {
  final items = ref.watch(cartProvider);
  return items.fold(0, (sum, item) => sum + item.quantity);
});
