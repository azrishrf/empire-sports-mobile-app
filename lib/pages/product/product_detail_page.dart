import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';
import '../auth/auth_page.dart';
import '../cart/cart_page.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _cartService = CartService();
  final _authService = AuthService();

  String _selectedSize = '';
  int _quantity = 1;
  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    if (widget.product.sizes.isNotEmpty) {
      _selectedSize = widget.product.sizes.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.darkBg,
        elevation: 0,
        leading: FadeIn(
          duration: const Duration(milliseconds: 400),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: FadeIn(
          duration: const Duration(milliseconds: 600),
          child: Text(
            'Product Details',
            style: AppTextStyles.h5.copyWith(color: AppColors.white),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageGallery(),
            _buildProductInfo(),
            _buildSizeSelector(),
            _buildQuantitySelector(),
            _buildDescription(),
            const SizedBox(height: 100), // Space for bottom button
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildImageGallery() {
    final images = widget.product.images.isNotEmpty
        ? widget.product.images
        : [widget.product.image];
    final image = images.first;

    return FadeInDown(
      duration: const Duration(milliseconds: 800),
      child: Container(
        height: 400,
        width: double.infinity,
        color: AppColors.white,
        child: (Uri.tryParse(image)?.hasAbsolutePath == true &&
                (image.startsWith('http://') || image.startsWith('https://')))
            ? CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.contain,
                placeholder: (context, url) => Container(
                  color: AppColors.gray100,
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  color: AppColors.gray100,
                  child: const Icon(
                    Icons.image_not_supported,
                    size: 64,
                    color: AppColors.gray400,
                  ),
                ),
              )
            : Image.asset(
                image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.gray100,
                  child: const Icon(
                    Icons.image_not_supported,
                    size: 64,
                    color: AppColors.gray400,
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildProductInfo() {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 200),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product.category.toUpperCase(),
              style: AppTextStyles.categoryLabel,
            ),
            const SizedBox(height: 8),
            Text(
              widget.product.name,
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'RM${widget.product.price.toStringAsFixed(2)}',
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.gray900,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: widget.product.availability == 'IN STOCK'
                        ? AppColors.green100
                        : AppColors.red100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.product.availability,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: widget.product.availability == 'IN STOCK'
                          ? AppColors.green600
                          : AppColors.red600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (widget.product.brand.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Brand: ',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  Text(
                    widget.product.brand,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSizeSelector() {
    if (widget.product.sizes.isEmpty) return const SizedBox.shrink();

    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 300),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Size',
              style: AppTextStyles.h5,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.product.sizes.map((size) {
                final isSelected = size == _selectedSize;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedSize = size);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.gray900 : AppColors.white,
                      border: Border.all(
                        color:
                            isSelected ? AppColors.gray900 : AppColors.gray300,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      size,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isSelected ? AppColors.white : AppColors.gray900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantitySelector() {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 400),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quantity',
              style: AppTextStyles.h5,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildQuantityButton(
                  icon: Icons.remove,
                  onPressed: () {
                    if (_quantity > 1) {
                      setState(() => _quantity--);
                    }
                  },
                ),
                const SizedBox(width: 16),
                Container(
                  width: 60,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.gray100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      _quantity.toString(),
                      style: AppTextStyles.h5,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                _buildQuantityButton(
                  icon: Icons.add,
                  onPressed: () {
                    setState(() => _quantity++);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.gray100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.gray900),
      ),
    );
  }

  Widget _buildDescription() {
    if (widget.product.description.isEmpty) return const SizedBox.shrink();

    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 500),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: AppTextStyles.h5,
            ),
            const SizedBox(height: 12),
            Text(
              widget.product.description,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.gray600,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return FadeInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.gray300.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: _isAddingToCart ? null : _handleAddToCart,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gray900,
              foregroundColor: AppColors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: _isAddingToCart
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.white,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_cart_outlined),
                      const SizedBox(width: 12),
                      Text(
                        'Add to Cart',
                        style: AppTextStyles.buttonLarge,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleAddToCart() async {
    final user = _authService.currentUser;

    if (user == null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
      return;
    }

    if (_selectedSize.isEmpty && widget.product.sizes.isNotEmpty) {
      _showError('Please select a size');
      return;
    }

    setState(() => _isAddingToCart = true);

    try {
      final cartItem = CartItem(
        id: '',
        productId: widget.product.id,
        name: widget.product.name,
        category: widget.product.category,
        price: widget.product.price,
        image: widget.product.image,
        size: _selectedSize,
        quantity: _quantity,
        inStock: widget.product.availability == 'IN STOCK',
      );

      await _cartService.addToCart(user.uid, cartItem);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Added to cart successfully!'),
            backgroundColor: AppColors.green600,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'VIEW CART',
              textColor: AppColors.white,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CartPage()),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      _showError('Failed to add to cart');
    } finally {
      if (mounted) {
        setState(() => _isAddingToCart = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.red500,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
