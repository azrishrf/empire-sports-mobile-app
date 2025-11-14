import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get cart items for user
  Stream<List<CartItem>> getCartItems(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CartItem.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }

  // Add item to cart
  Future<void> addToCart(String userId, CartItem item) async {
    final cartRef =
        _firestore.collection('users').doc(userId).collection('cart');

    // Check if item with same product ID and size already exists
    final existing = await cartRef
        .where('productId', isEqualTo: item.productId)
        .where('size', isEqualTo: item.size)
        .get();

    if (existing.docs.isNotEmpty) {
      // Update quantity if item exists
      final doc = existing.docs.first;
      final currentQuantity = doc.data()['quantity'] as int;
      await doc.reference.update({
        'quantity': currentQuantity + item.quantity,
      });
    } else {
      // Add new item
      await cartRef.add(item.toFirestore());
    }
  }

  // Update item quantity
  Future<void> updateQuantity(
      String userId, String cartItemId, int quantity) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(cartItemId)
        .update({'quantity': quantity});
  }

  // Remove item from cart
  Future<void> removeFromCart(String userId, String cartItemId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(cartItemId)
        .delete();
  }

  // Clear cart
  Future<void> clearCart(String userId) async {
    final cartItems = await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();

    for (var doc in cartItems.docs) {
      await doc.reference.delete();
    }
  }

  // Get cart count
  Future<int> getCartCount(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .get();

    return snapshot.docs.fold<int>(
      0,
      (sum, doc) => sum + (doc.data()['quantity'] as int? ?? 0),
    );
  }
}
