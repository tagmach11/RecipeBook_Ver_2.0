import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/recipe_provider.dart';
import '../models/recipe.dart';
import '../models/ingredient.dart';
import '../utils/ingredient_icons.dart';
import 'recipe_detail_screen.dart';

enum IngredientCategory {
  all('전체'),
  vegetable('채소'),
  meat('고기'),
  dairy('유제품'),
  sauce('소스'),
  other('기타');

  final String label;
  const IngredientCategory(this.label);
}

class FridgeIngredient {
  final String id;
  final String name;
  final String emoji;
  final double quantity;
  final String unit;
  final IngredientCategory category;
  final DateTime? expiryDate; // 유통기한

  FridgeIngredient({
    required this.id,
    required this.name,
    required this.emoji,
    required this.quantity,
    required this.unit,
    required this.category,
    this.expiryDate,
  });

  // 유통기한 상태 (초록/노랑/빨강) - 정확한 날짜 계산
  ExpiryStatus get expiryStatus {
    if (expiryDate == null) return ExpiryStatus.none;
    
    final now = DateTime.now();
    final expiry = expiryDate!;
    
    // 날짜만 비교 (시간 제외)
    final nowDate = DateTime(now.year, now.month, now.day);
    final expiryDateOnly = DateTime(expiry.year, expiry.month, expiry.day);
    
    final daysUntilExpiry = expiryDateOnly.difference(nowDate).inDays;
    
    if (daysUntilExpiry < 0) return ExpiryStatus.expired; // 만료됨
    if (daysUntilExpiry == 0) return ExpiryStatus.warning; // 오늘 만료
    if (daysUntilExpiry <= 3) return ExpiryStatus.warning; // 3일 이내
    return ExpiryStatus.good; // 양호 (3일 초과)
  }
}

enum ExpiryStatus {
  none,
  good,
  warning,
  expired,
}

class FridgeScreen extends StatefulWidget {
  const FridgeScreen({super.key});

  @override
  State<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends State<FridgeScreen> {
  IngredientCategory _selectedCategory = IngredientCategory.all;

  // 재료 데이터 (Stateful로 변경)
  List<FridgeIngredient> _ingredients = [
    FridgeIngredient(
      id: '1',
      name: '양파',
      emoji: '🧅',
      quantity: 3,
      unit: '개',
      category: IngredientCategory.vegetable,
      expiryDate: DateTime.now().add(const Duration(days: 5)),
    ),
    FridgeIngredient(
      id: '2',
      name: '당근',
      emoji: '🥕',
      quantity: 2,
      unit: '개',
      category: IngredientCategory.vegetable,
      expiryDate: DateTime.now().add(const Duration(days: 2)),
    ),
    FridgeIngredient(
      id: '3',
      name: '돼지고기',
      emoji: '🥩',
      quantity: 300,
      unit: 'g',
      category: IngredientCategory.meat,
      expiryDate: DateTime.now().add(const Duration(days: 1)),
    ),
    FridgeIngredient(
      id: '4',
      name: '우유',
      emoji: '🥛',
      quantity: 1,
      unit: 'L',
      category: IngredientCategory.dairy,
      expiryDate: DateTime.now().subtract(const Duration(days: 1)),
    ),
    FridgeIngredient(
      id: '5',
      name: '치즈',
      emoji: '🧀',
      quantity: 200,
      unit: 'g',
      category: IngredientCategory.dairy,
      expiryDate: DateTime.now().add(const Duration(days: 7)),
    ),
    FridgeIngredient(
      id: '6',
      name: '고춧가루',
      emoji: '🌶️',
      quantity: 50,
      unit: 'g',
      category: IngredientCategory.sauce,
    ),
    FridgeIngredient(
      id: '7',
      name: '마늘',
      emoji: '🧄',
      quantity: 5,
      unit: '쪽',
      category: IngredientCategory.vegetable,
      expiryDate: DateTime.now().add(const Duration(days: 10)),
    ),
    FridgeIngredient(
      id: '8',
      name: '계란',
      emoji: '🥚',
      quantity: 6,
      unit: '개',
      category: IngredientCategory.other,
      expiryDate: DateTime.now().add(const Duration(days: 4)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        final filteredIngredients = _selectedCategory == IngredientCategory.all
            ? _ingredients
            : _ingredients.where((ing) => ing.category == _selectedCategory).toList();

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1E1D1A) : const Color(0xFFFDFBF8),
          body: SafeArea(
            child: Container(
              color: isDark ? const Color(0xFF1E1D1A) : const Color(0xFFFDFBF8),
              child: Column(
                children: [
                  // 상단 헤더
                  _buildHeader(isDark),
                  // 카테고리 필터
                  _buildCategoryFilter(isDark),
                  // 재료 목록
                  Expanded(
                    child: Container(
                      color: isDark ? const Color(0xFF1E1D1A) : const Color(0xFFFDFBF8),
                      child: filteredIngredients.isEmpty
                          ? _buildEmptyState(isDark)
                          : _buildIngredientGrid(filteredIngredients, isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddIngredientDialog(isDark),
            backgroundColor: const Color(0xFFFF8F66),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  // 상단 헤더
  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '내 냉장고',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '보유 중인 재료를 확인하세요.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 카테고리 필터
  Widget _buildCategoryFilter(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: IngredientCategory.values.map((category) {
            final isSelected = _selectedCategory == category;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFF8F66)
                        : (isDark ? const Color(0xFF2B2B28) : Colors.white),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(0xFFFF8F66).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Center(
                    child: Text(
                      category.label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? Colors.white
                            : (isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // 재료 그리드
  Widget _buildIngredientGrid(List<FridgeIngredient> ingredients, bool isDark) {
    return GridView.builder(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85, // 카드 높이 증가 (오버플로우 방지)
      ),
      itemCount: ingredients.length,
      itemBuilder: (context, index) {
        return _buildIngredientCard(ingredients[index], isDark);
      },
    );
  }

  // 재료 카드
  Widget _buildIngredientCard(FridgeIngredient ingredient, bool isDark) {
    return GestureDetector(
      onLongPress: () {
        _showDeleteDialog(ingredient, isDark);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 30,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 재료 아이콘
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: Text(
                    ingredient.emoji,
                    style: const TextStyle(
                      fontSize: 36,
                      height: 1.0,
                      letterSpacing: 0,
                    ),
                    textHeightBehavior: const TextHeightBehavior(
                      applyHeightToFirstAscent: false,
                      applyHeightToLastDescent: false,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // 재료 이름
              Expanded(
                flex: 1,
                child: Text(
                  ingredient.name,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 2),
              // 수량/단위
              Expanded(
                flex: 1,
                child: Text(
                  '${ingredient.quantity}${ingredient.unit}',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w400,
                    color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 2),
              // 유통기한 점
              if (ingredient.expiryDate != null)
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: _getExpiryColor(ingredient.expiryStatus),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // 삭제 확인 다이얼로그
  void _showDeleteDialog(FridgeIngredient ingredient, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF2B2B28) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          '재료 삭제',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        content: Text(
          '${ingredient.name}을(를) 삭제하시겠습니까?',
          style: TextStyle(
            color: isDark ? Colors.white.withOpacity(0.8) : Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              '취소',
              style: TextStyle(
                color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              _removeIngredient(ingredient.id);
              Navigator.pop(context);
            },
            child: const Text(
              '삭제',
              style: TextStyle(
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 유통기한 색상
  Color _getExpiryColor(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.good:
        return Colors.green;
      case ExpiryStatus.warning:
        return Colors.orange;
      case ExpiryStatus.expired:
        return Colors.red;
      case ExpiryStatus.none:
        return Colors.transparent;
    }
  }

  // 빈 상태
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🧊',
            style: const TextStyle(fontSize: 80),
          ),
          const SizedBox(height: 16),
          Text(
            '냉장고가 비어있어요',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            ),
          ),
        ],
      ),
    );
  }

  // 레시피 추천 섹션
  Widget _buildRecipeRecommendations(bool isDark) {
    return Consumer<RecipeProvider>(
      builder: (context, recipeProvider, child) {
        // 현재 재료로 만들 수 있는 레시피 찾기 (간단한 예시)
        final availableRecipes = recipeProvider.recipes.take(3).toList();

        if (availableRecipes.isEmpty) return const SizedBox.shrink();

        return Container(
          height: 180,
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFFDFBF8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '이 재료로 만들 수 있는 요리',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: availableRecipes.length,
                  itemBuilder: (context, index) {
                    return _buildRecipeCard(availableRecipes[index], isDark);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 추천 레시피 카드
  Widget _buildRecipeCard(Recipe recipe, bool isDark) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(recipe: recipe),
          ),
        );
      },
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: recipe.imageUrl != null
                  ? Image.network(
                      recipe.imageUrl!,
                      width: double.infinity,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 80,
                          color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                          child: Center(
                            child: Text(
                              recipe.ingredients.isNotEmpty ? recipe.ingredients[0].emoji : '🍽️',
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      width: double.infinity,
                      height: 80,
                      color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                      child: Center(
                        child: Text(
                          recipe.ingredients.isNotEmpty ? recipe.ingredients[0].emoji : '🍽️',
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
            ),
            // 정보
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  recipe.title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 재료 추가 다이얼로그
  void _showAddIngredientDialog(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddFridgeIngredientDialog(
        isDark: isDark,
        onAdd: (ingredient) {
          setState(() {
            _ingredients.add(ingredient);
          });
        },
      ),
    );
  }

  // 재료 삭제
  void _removeIngredient(String id) {
    setState(() {
      _ingredients.removeWhere((ing) => ing.id == id);
    });
  }
}

// 재료 추가 다이얼로그
class _AddFridgeIngredientDialog extends StatefulWidget {
  final bool isDark;
  final Function(FridgeIngredient) onAdd;

  const _AddFridgeIngredientDialog({
    required this.isDark,
    required this.onAdd,
  });

  @override
  State<_AddFridgeIngredientDialog> createState() => _AddFridgeIngredientDialogState();
}

class _AddFridgeIngredientDialogState extends State<_AddFridgeIngredientDialog> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedEmoji = '🥘';
  IngredientCategory _selectedCategory = IngredientCategory.vegetable;
  DateTime? _selectedExpiryDate;
  String _selectedUnit = '개';

  // 단위 목록
  final List<String> _units = [
    '개',
    'g',
    'kg',
    'L',
    'ml',
    '큰술',
    '작은술',
    '컵',
    '봉지',
    '팩',
    '쪽',
    '대',
    '줄기',
    '장',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _addIngredient() {
    final name = _nameController.text.trim();
    final quantity = double.tryParse(_quantityController.text) ?? 1.0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('재료명을 입력해주세요'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final ingredient = FridgeIngredient(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      emoji: _selectedEmoji,
      quantity: quantity,
      unit: _selectedUnit,
      category: _selectedCategory,
      expiryDate: _selectedExpiryDate,
    );

    widget.onAdd(ingredient);
    Navigator.pop(context);
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: const Color(0xFFFF8F66),
              onPrimary: Colors.white,
              surface: widget.isDark ? const Color(0xFF2B2B28) : Colors.white,
              onSurface: widget.isDark ? Colors.white : Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // 헤더
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '재료 추가',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark ? const Color(0xFFF4F4F4) : const Color(0xFF1A1A1A),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
                color: widget.isDark ? Colors.white : Colors.black,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 재료명
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: '재료명',
              labelStyle: TextStyle(
                color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              filled: true,
              fillColor: widget.isDark ? const Color(0xFF1E1D1A) : Colors.grey[100]!,
            ),
            style: TextStyle(
              color: widget.isDark ? Colors.white : Colors.black,
            ),
            onChanged: (value) {
              // 이모지 자동 선택
              setState(() {
                _selectedEmoji = IngredientIcons.getIcon(value);
              });
            },
          ),
          const SizedBox(height: 16),
          // 수량
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '수량',
              labelStyle: TextStyle(
                color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              filled: true,
              fillColor: widget.isDark ? const Color(0xFF1E1D1A) : Colors.grey[100]!,
            ),
            style: TextStyle(
              color: widget.isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          // 단위 선택
          Text(
            '단위',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: widget.isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _units.length,
              itemBuilder: (context, index) {
                final unit = _units[index];
                final isSelected = _selectedUnit == unit;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedUnit = unit;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFFF8F66)
                            : (widget.isDark ? const Color(0xFF1E1D1A) : Colors.grey[200]!),
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected
                            ? null
                            : Border.all(
                                color: widget.isDark
                                    ? Colors.white.withOpacity(0.1)
                                    : Colors.grey[300]!,
                                width: 1,
                              ),
                      ),
                      child: Center(
                        child: Text(
                          unit,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: isSelected
                                ? Colors.white
                                : (widget.isDark
                                    ? Colors.white.withOpacity(0.7)
                                    : Colors.grey[700]!),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          // 카테고리 선택
          Text(
            '카테고리',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: widget.isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: IngredientCategory.values
                .where((cat) => cat != IngredientCategory.all)
                .map((category) {
              final isSelected = _selectedCategory == category;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFF8F66)
                        : (widget.isDark ? const Color(0xFF1E1D1A) : Colors.grey[200]!),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : (widget.isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // 유통기한 선택
          GestureDetector(
            onTap: _selectExpiryDate,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF1E1D1A) : Colors.grey[100]!,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.isDark ? Colors.white.withOpacity(0.1) : Colors.grey[300]!,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '유통기한',
                        style: TextStyle(
                          fontSize: 14,
                          color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedExpiryDate != null
                            ? '${_selectedExpiryDate!.year}.${_selectedExpiryDate!.month.toString().padLeft(2, '0')}.${_selectedExpiryDate!.day.toString().padLeft(2, '0')}'
                            : '선택 안 함',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: widget.isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.calendar_today,
                    color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // 추가 버튼
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _addIngredient,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8F66),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                '추가하기',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

