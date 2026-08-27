import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'product_providers.dart';

const _prefsKey = 'favorite_product_ids';

/// PROVIDER 5 — StateNotifierProvider: favorites, persisted locally
/// via SharedPreferences so they survive an app restart.
class FavoritesNotifier extends StateNotifier<Set<int>> {
  FavoritesNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_prefsKey) ?? [];
    state = stored.map(int.parse).toSet();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _prefsKey,
      state.map((id) => id.toString()).toList(),
    );
  }

  Future<void> toggle(int productId) async {
    if (state.contains(productId)) {
      state = {...state}..remove(productId);
    } else {
      state = {...state, productId};
    }
    await _persist();
  }

  bool isFavorite(int productId) => state.contains(productId);
}

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, Set<int>>((ref) {
  return FavoritesNotifier();
});

/// Derived provider: cross-references favorite ids with the fetched
/// catalog to build the list shown on the Favorites screen.
final favoriteProductsProvider = Provider((ref) {
  final favoriteIds = ref.watch(favoritesProvider);
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.whenData(
    (products) => products.where((p) => favoriteIds.contains(p.id)).toList(),
  );
});
