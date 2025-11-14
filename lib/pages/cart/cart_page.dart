import 'package:animate_do/animate_do.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/cart_item_model.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _cartService = CartService();
  final _authService = AuthService();

  final Set<String> _removingItems = {};
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cart'),
        ),
        body: const Center(
          child: Text('Please sign in to view your cart'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: FadeIn(
          duration: const Duration(milliseconds: 400),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.gray900),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: FadeIn(
          duration: const Duration(milliseconds: 600),
          child: Text(
            'Shopping Cart',
            style: AppTextStyles.h5.copyWith(color: AppColors.gray900),
          ),
        ),
      ),
      body: StreamBuilder<List<CartItem>>(
        stream: _cartService.getCartItems(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryGreen,
                ),
              ),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text(
                'Error loading cart',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.gray500,
                ),
              ),
            );
          }

          final cartItems = snapshot.data!;

          if (cartItems.isEmpty) {
            return _buildEmptyCart();
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    return FadeInUp(
                      duration: const Duration(milliseconds: 400),
                      delay: Duration(milliseconds: 50 * index),
                      child: _buildCartItem(cartItems[index], user.uid),
                    );
                  },
                ),
              ),
              _buildSummary(cartItems, user.uid),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyCart() {
    return FadeIn(
      duration: const Duration(milliseconds: 600),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 80,
                color: AppColors.gray400,
              ),
              const SizedBox(height: 24),
              Text(
                'Your cart is empty',
                style: AppTextStyles.h4,
              ),
              const SizedBox(height: 12),
              Text(
                'Looks like you haven\'t added any items to your cart yet',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.gray600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gray900,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined),
                    const SizedBox(width: 8),
                    Text(
                      'Continue Shopping',
                      style: AppTextStyles.buttonLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCartItem(CartItem item, String userId) {
    final isRemoving = _removingItems.contains(item.id);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      transform: Matrix4.translationValues(
        isRemoving ? -MediaQuery.of(context).size.width : 0,
        0,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gray200),
          boxShadow: [
            BoxShadow(
              color: AppColors.gray200.withOpacity(0.5),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: item.image,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 80,
                  height: 80,
                  color: AppColors.gray100,
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 80,
                  height: 80,
                  color: AppColors.gray100,
                  child: const Icon(
                    Icons.image_not_supported,
                    color: AppColors.gray400,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.category,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.gray600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (item.size.isNotEmpty) ...[
                        Text(
                          'Size: ${item.size}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: item.inStock
                              ? AppColors.green100
                              : AppColors.red100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item.inStock ? 'In Stock' : 'Out of Stock',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: item.inStock
                                ? AppColors.green600
                                : AppColors.red600,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      // Quantity controls
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.gray100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            _buildQuantityButton(
                              icon: Icons.remove,
                              onPressed: () {
                                if (item.quantity > 1) {
                                  _cartService.updateQuantity(
                                    userId,
                                    item.id,
                                    item.quantity - 1,
                                  );
                                }
                              },
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                item.quantity.toString(),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            _buildQuantityButton(
                              icon: Icons.add,
                              onPressed: () {
                                _cartService.updateQuantity(
                                  userId,
                                  item.id,
                                  item.quantity + 1,
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // Price
                      Text(
                        'RM${item.subtotal.toStringAsFixed(2)}',
                        style: AppTextStyles.priceText.copyWith(
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Remove button
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.gray400,
                size: 20,
              ),
              onPressed: () => _handleRemoveItem(userId, item.id),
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
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: AppColors.gray900),
      ),
    );
  }

  Widget _buildSummary(List<CartItem> items, String userId) {
    final subtotal = items.fold<double>(
      0,
      (sum, item) => sum + item.subtotal,
    );
    final shippingFee = 0.0;
    final discount = 0.0;
    final total = subtotal + shippingFee - discount;

    return FadeInUp(
      duration: const Duration(milliseconds: 600),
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSummaryRow('Subtotal', subtotal),
              const SizedBox(height: 12),
              _buildSummaryRow('Shipping Fee', shippingFee, isFree: true),
              const SizedBox(height: 12),
              _buildSummaryRow('Discount', discount),
              const Divider(height: 24),
              _buildSummaryRow('Total', total, isTotal: true),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isProcessing ? null : () => _handleCheckout(total),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gray900,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: const Size(double.infinity, 0),
                ),
                child: _isProcessing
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
                          const Icon(Icons.shopping_bag_outlined),
                          const SizedBox(width: 12),
                          Text(
                            'Proceed to Checkout',
                            style: AppTextStyles.buttonLarge,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isFree = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.h5
              : AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.gray600,
                ),
        ),
        Text(
          isFree && amount == 0 ? 'FREE' : 'RM${amount.toStringAsFixed(2)}',
          style: isTotal
              ? AppTextStyles.h4
              : isFree && amount == 0
                  ? AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.green600,
                      fontWeight: FontWeight.w600,
                    )
                  : AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
        ),
      ],
    );
  }

  Future<void> _handleRemoveItem(String userId, String itemId) async {
    setState(() => _removingItems.add(itemId));

    await Future.delayed(const Duration(milliseconds: 300));

    try {
      await _cartService.removeFromCart(userId, itemId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to remove item'),
            backgroundColor: AppColors.red500,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _removingItems.remove(itemId));
      }
    }
  }

  Future<void> _handleCheckout(double total) async {
    setState(() => _isProcessing = true);

    // Simulate checkout process
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isProcessing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Checkout total: RM${total.toStringAsFixed(2)}',
          ),
          backgroundColor: AppColors.green600,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
