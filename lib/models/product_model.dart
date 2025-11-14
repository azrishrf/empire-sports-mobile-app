class Product {
  final String id;
  final String category;
  final String name;
  final double price;
  final String image;
  final List<String> images;
  final List<String> sizes;
  final String availability;
  final String description;
  final String brand;
  final String colorway;
  final String material;
  final String gender;

  Product({
    required this.id,
    required this.category,
    required this.name,
    required this.price,
    required this.image,
    this.images = const [],
    this.sizes = const [],
    this.availability = 'IN STOCK',
    this.description = '',
    this.brand = '',
    this.colorway = '',
    this.material = '',
    this.gender = '',
  });

  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    double _parsePrice(dynamic value) {
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        // Remove "RM" prefix and any whitespace, then parse
        String cleanedValue =
            value.replaceAll('RM', '').replaceAll(RegExp(r'\s+'), '');
        return double.tryParse(cleanedValue) ?? 0;
      }
      return 0;
    }

    List<String> _parseStringList(dynamic value) {
      if (value is Iterable) {
        return value
            .map((item) => item?.toString() ?? '')
            .where((item) => item.isNotEmpty)
            .toList();
      }
      if (value is String && value.isNotEmpty) {
        return [value];
      }
      return const [];
    }

    String _normalizeImagePath(String path) {
      if (path.isEmpty) return '';
      // If it's a URL, return as is
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return path;
      }
      // Convert /images/... to assets/images/...
      if (path.startsWith('/images/')) {
        return 'assets${path}';
      }
      // If it already starts with assets, return as is
      if (path.startsWith('assets/')) {
        return path;
      }
      // Otherwise, assume it's a relative path and prepend assets/
      return 'assets/$path';
    }

    List<String> _normalizeImagePaths(List<String> paths) {
      return paths.map((path) => _normalizeImagePath(path)).toList();
    }

    return Product(
      id: id,
      category: data['category'] ?? '',
      name: data['name'] ?? '',
      price: _parsePrice(data['price']),
      image: _normalizeImagePath(data['image'] ?? ''),
      images: _normalizeImagePaths(_parseStringList(data['images'])),
      sizes: _parseStringList(data['sizes']),
      availability: data['availability'] ?? 'IN STOCK',
      description: data['description'] ?? '',
      brand: data['brand'] ?? '',
      colorway: data['colorway'] ?? '',
      material: data['material'] ?? '',
      gender: data['gender'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'category': category,
      'name': name,
      'price': price,
      'image': image,
      'images': images,
      'sizes': sizes,
      'availability': availability,
      'description': description,
      'brand': brand,
      'colorway': colorway,
      'material': material,
      'gender': gender,
    };
  }
}
