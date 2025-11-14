import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all products
  Stream<List<Product>> getAllProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      try {
        final products = snapshot.docs
            .map((doc) => Product.fromFirestore(doc.data(), doc.id))
            .toList();
        developer.log(
          'Fetched ${products.length} products',
          name: 'ProductService.getAllProducts',
        );
        return products;
      } catch (error, stackTrace) {
        developer.log(
          'Failed to map product documents: $error',
          name: 'ProductService.getAllProducts',
          error: error,
          stackTrace: stackTrace,
        );
        rethrow;
      }
    });
  }

  // Get products by category
  Stream<List<Product>> getProductsByCategory(String category) {
    return _firestore
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Product.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  // Get product by ID
  Future<Product?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection('products').doc(id).get();
      if (doc.exists) {
        return Product.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get featured products (top 8)
  Stream<List<Product>> getFeaturedProducts() {
    return _firestore.collection('products').limit(6).snapshots().map(
      (snapshot) {
        try {
          final products = snapshot.docs
              .map((doc) => Product.fromFirestore(doc.data(), doc.id))
              .toList();
          developer.log(
            'Fetched ${products.length} featured products',
            name: 'ProductService.getFeaturedProducts',
          );
          return products;
        } catch (error, stackTrace) {
          developer.log(
            'Failed to map featured product documents: $error',
            name: 'ProductService.getFeaturedProducts',
            error: error,
            stackTrace: stackTrace,
          );
          rethrow;
        }
      },
    );
  }

  // Search products
  Stream<List<Product>> searchProducts(String query) {
    return _firestore.collection('products').snapshots().map((snapshot) {
      try {
        final products = snapshot.docs
            .map((doc) => Product.fromFirestore(doc.data(), doc.id))
            .where((product) =>
                product.name.toLowerCase().contains(query.toLowerCase()) ||
                product.category.toLowerCase().contains(query.toLowerCase()) ||
                product.brand.toLowerCase().contains(query.toLowerCase()))
            .toList();
        developer.log(
          'Search for "$query" returned ${products.length} matches',
          name: 'ProductService.searchProducts',
        );
        return products;
      } catch (error, stackTrace) {
        developer.log(
          'Failed to search products: $error',
          name: 'ProductService.searchProducts',
          error: error,
          stackTrace: stackTrace,
        );
        rethrow;
      }
    });
  }
}
