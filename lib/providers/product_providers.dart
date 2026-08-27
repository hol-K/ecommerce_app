import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/product.dart';
import '../repositories/product_repository.dart';

enum SortOption { relevance, priceAsc, priceDesc, ratingDesc }

extension SortOptionLabel on SortOption {
  String get label {
    switch (this) {
      case SortOption.relevance:
        return 'Pertinence';
      case SortOption.priceAsc:
        return 'Prix croissant';
      case SortOption.priceDesc:
        return 'Prix décroissant';
      case SortOption.ratingDesc:
        return 'Meilleures notes';
    }
  }
}

/// Swap this provider's implementation to point at a real API later —
/// nothing that depends on [productsProvider] needs to change.
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return MockProductRepository();
});

/// PROVIDER 1 — FutureProvider: fetches the catalog asynchronously and
/// exposes it as an `AsyncValue<List<Product>>` (loading/data/error).
final productsProvider = FutureProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).fetchProducts();
});

/// PROVIDER 2 — StateProvider: the selected category filter.
final categoryFilterProvider = StateProvider<String>((ref) => 'Tous');

/// PROVIDER 3 — StateProvider: the selected sort option.
final sortOptionProvider =
    StateProvider<SortOption>((ref) => SortOption.relevance);

/// StateProvider: live search text typed by the user.
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Derived/computed provider — combines the raw catalog with the
/// filter/sort/search state. Widgets only ever read *this*, so the
/// filtering logic lives in exactly one place instead of being
/// duplicated across screens.
final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final category = ref.watch(categoryFilterProvider);
  final sort = ref.watch(sortOptionProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return productsAsync.whenData((products) {
    final result = products.where((p) {
      final matchesCategory = category == 'Tous' || p.category == category;
      final matchesQuery =
          query.isEmpty || p.name.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (sort) {
      case SortOption.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.ratingDesc:
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortOption.relevance:
        break;
    }
    return result;
  });
});

/// The list of categories available, derived from the fetched catalog.
final categoriesProvider = Provider<AsyncValue<List<String>>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.whenData((products) {
    final categories = products.map((p) => p.category).toSet().toList()..sort();
    return ['Tous', ...categories];
  });
});

/// Provider.family — looks up a single product by id for the detail
/// screen, reusing the already-fetched catalog instead of a new call.
final productByIdProvider = Provider.family<Product?, int>((ref, id) {
  final productsAsync = ref.watch(productsProvider);
  return productsAsync.maybeWhen(
    data: (products) {
      for (final p in products) {
        if (p.id == id) return p;
      }
      return null;
    },
    orElse: () => null,
  );
});
