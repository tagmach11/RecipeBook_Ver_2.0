import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/theme_provider.dart';
import '../models/ingredient.dart';
import '../theme/app_theme.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        
        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              '장바구니',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
            ),
            centerTitle: true,
          ),
          body: Consumer<CartProvider>(
            builder: (context, cartProvider, child) {
              final cartItems = cartProvider.cartItems;

              if (cartItems.isEmpty) {
                return _buildEmptyCart(isDark);
              }

              return Column(
                children: [
                  Expanded(
                    child: _buildCartItemsList(context, cartItems, isDark),
                  ),
                  _buildBottomSummary(context, cartProvider, isDark),
                ],
              );
            },
          ),
        );
      },
    );
  }

  // 빈 장바구니 화면
  Widget _buildEmptyCart(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '🛒',
                style: TextStyle(fontSize: 64),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            '아직 담긴 재료가 없어요!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.grey[700]!,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              '레시피를 열고 + 버튼을 눌러 재료를 담아보세요.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[500]!,
                fontWeight: FontWeight.w300,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 장바구니 아이템 리스트
  Widget _buildCartItemsList(BuildContext context, List<Ingredient> cartItems, bool isDark) {
    final recipeProvider = Provider.of<RecipeProvider>(context, listen: false);
    
    // 레시피별로 그룹화
    final Map<String?, List<Ingredient>> groupedItems = {};
    for (var item in cartItems) {
      final recipeId = item.recipeId;
      if (!groupedItems.containsKey(recipeId)) {
        groupedItems[recipeId] = [];
      }
      groupedItems[recipeId]!.add(item);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 레시피별 그룹
          ...groupedItems.entries.map((entry) {
            final recipeId = entry.key;
            final items = entry.value;
            final recipe = recipeId != null
                ? recipeProvider.getRecipeById(recipeId)
                : null;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 레시피 안내 카드
                if (recipe != null) _buildRecipeInfoCard(recipe.title, isDark),
                const SizedBox(height: 16),
                // 재료 카드들
                ...items.map((ingredient) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _CartItemCard(
                        ingredient: ingredient,
                        onRemove: () {
                          Provider.of<CartProvider>(context, listen: false)
                              .removeFromCart(ingredient.id);
                        },
                        onUpdateQuantity: (quantity) {
                          Provider.of<CartProvider>(context, listen: false)
                              .updateQuantity(ingredient.id, quantity);
                        },
                        isDark: isDark,
                      ),
                    )),
                const SizedBox(height: 8),
              ],
            );
          }),
        ],
      ),
    );
  }

  // 레시피 안내 카드
  Widget _buildRecipeInfoCard(String recipeName, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFFFF4E8),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFFFF8F66).withOpacity(0.2) : Colors.orange[100]!,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Text(
                '💡',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$recipeName 레시피에서 필요한 재료가 자동으로 담겼어요.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
                fontWeight: FontWeight.w400,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 하단 요약
  Widget _buildBottomSummary(BuildContext context, CartProvider cartProvider, bool isDark) {
    final totalItems = cartProvider.cartItems.length;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '총 $totalItems개 재료',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '구매하기',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                // 구매하기 기능 (추후 구현)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('구매 기능은 준비 중입니다 🛒'),
                    backgroundColor: Color(0xFFFF8F66),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8F66),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                elevation: 8,
                shadowColor: const Color(0xFFFF8F66).withOpacity(0.4),
              ),
              child: const Text(
                '구매하기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 장바구니 아이템 카드
class _CartItemCard extends StatefulWidget {
  final Ingredient ingredient;
  final VoidCallback onRemove;
  final Function(double) onUpdateQuantity;
  final bool isDark;

  const _CartItemCard({
    required this.ingredient,
    required this.onRemove,
    required this.onUpdateQuantity,
    required this.isDark,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard> {
  late double _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.ingredient.quantity;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // 재료 아이콘
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                widget.ingredient.emoji,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // 재료 정보
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.ingredient.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_quantity.toStringAsFixed(_quantity.truncateToDouble() == _quantity ? 0 : 1)} ${widget.ingredient.unit}',
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          // 수량 조절 버튼
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _QuantityButton(
                icon: Icons.remove,
                onPressed: () {
                  if (_quantity > 0.5) {
                    setState(() {
                      _quantity -= 0.5;
                      widget.onUpdateQuantity(_quantity);
                    });
                  }
                },
                isDark: widget.isDark,
              ),
              const SizedBox(width: 12),
              Text(
                _quantity.toStringAsFixed(_quantity.truncateToDouble() == _quantity ? 0 : 1),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: widget.isDark ? Colors.white : Colors.grey[700]!,
                ),
              ),
              const SizedBox(width: 12),
              _QuantityButton(
                icon: Icons.add,
                onPressed: () {
                  setState(() {
                    _quantity += 0.5;
                    widget.onUpdateQuantity(_quantity);
                  });
                },
                isDark: widget.isDark,
              ),
            ],
          ),
          const SizedBox(width: 12),
          // 삭제 버튼
          GestureDetector(
            onTap: widget.onRemove,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: widget.isDark ? Colors.red.withOpacity(0.2) : Colors.red[50]!,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_outline,
                size: 18,
                color: Colors.red[400],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 수량 조절 버튼
class _QuantityButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isDark;

  const _QuantityButton({
    required this.icon,
    required this.onPressed,
    required this.isDark,
  });

  @override
  State<_QuantityButton> createState() => _QuantityButtonState();
}

class _QuantityButtonState extends State<_QuantityButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        _controller.forward();
        widget.onPressed();
      },
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: widget.isDark ? const Color(0xFF2B2B28) : Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            widget.icon,
            size: 16,
            color: widget.isDark ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
      ),
    );
  }
}
