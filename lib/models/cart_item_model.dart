class CartItem {
  final String id;
  final String productId;
  final String name;
  final String category;
  final double price;
  final String image;
  final String size;
  int quantity;
  final bool inStock;

  CartItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.category,
    required this.price,
    required this.image,
    required this.size,
    this.quantity = 1,
    this.inStock = true,
  });

  double get subtotal => price * quantity;

  factory CartItem.fromFirestore(Map<String, dynamic> data, String id) {
    return CartItem(
      id: id,
      productId: data['productId'] ?? '',
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      image: data['image'] ?? '',
      size: data['size'] ?? '',
      quantity: data['quantity'] ?? 1,
      inStock: data['inStock'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'name': name,
      'category': category,
      'price': price,
      'image': image,
      'size': size,
      'quantity': quantity,
      'inStock': inStock,
    };
  }
}
