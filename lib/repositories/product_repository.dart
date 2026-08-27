import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/product.dart';

/// Abstraction over "where products come from". The rest of the app
/// only ever depends on this interface, never on the concrete source —
/// swapping the mock for a real HTTP API later means changing one class.
abstract class ProductRepository {
  Future<List<Product>> fetchProducts();
}

/// Simulates a remote API: reads a bundled JSON asset with a small
/// artificial network delay, so loading/error states are exercised
/// exactly as they would be against a real backend.
class MockProductRepository implements ProductRepository {
  @override
  Future<List<Product>> fetchProducts() async {
    await Future.delayed(const Duration(milliseconds: 900));
    final raw = await rootBundle.loadString('assets/data/products.json');
    final List<dynamic> data = json.decode(raw) as List<dynamic>;
    return data
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
