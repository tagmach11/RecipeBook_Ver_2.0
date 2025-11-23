import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../theme/app_theme.dart';
import '../providers/recipe_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/profile_provider.dart';
import '../models/recipe.dart';
import '../models/ingredient.dart';
import 'recipe_detail_screen.dart';
import 'register_screen.dart';
import 'cart_screen.dart';
import 'settings_screen.dart';

class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recipeProvider = Provider.of<RecipeProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final profileProvider = Provider.of<ProfileProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    // 나의 레시피 (예시로 최근 3개)
    final myRecipes = recipeProvider.recipes.take(3).toList();
    
    // 저장한 레시피 (예시로 하트 표시된 레시피)
    final savedRecipes = recipeProvider.recipes.take(2).toList();
    
    // 최근 본 레시피 (예시로 최근 5개)
    final recentRecipes = recipeProvider.recipes.take(5).toList();
    
    // 장바구니 재료
    final cartIngredients = cartProvider.cartItems;
    final uniqueIngredients = cartIngredients.toSet().toList().take(4).toList();

    // 설정된 위젯 순서대로 정렬
    final visibleWidgets = profileProvider.visibleWidgets;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
        elevation: 0,
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.settings_outlined, size: 22),
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
        child: Column(
          children: _buildWidgetsInOrder(
            context: context,
            visibleWidgets: visibleWidgets,
            myRecipes: myRecipes,
            savedRecipes: savedRecipes,
            recentRecipes: recentRecipes,
            cartIngredients: cartIngredients,
            uniqueIngredients: uniqueIngredients,
            isDark: isDark,
            profileProvider: profileProvider,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegisterScreen()),
          );
        },
        backgroundColor: const Color(0xFFFF775E),
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // 위젯들을 순서대로 빌드
  List<Widget> _buildWidgetsInOrder({
    required BuildContext context,
    required List<DashboardWidgetConfig> visibleWidgets,
    required List<Recipe> myRecipes,
    required List<Recipe> savedRecipes,
    required List<Recipe> recentRecipes,
    required List<Ingredient> cartIngredients,
    required List<Ingredient> uniqueIngredients,
    required bool isDark,
    required ProfileProvider profileProvider,
  }) {
    final List<Widget> widgets = [];
    
    for (var config in visibleWidgets) {
      Widget? widget;
      double spacing = 32;
      
      switch (config.widget) {
        case DashboardWidget.profile:
          widget = _buildProfileSection(isDark, profileProvider);
          break;
        case DashboardWidget.myRecipes:
          widget = _buildMyRecipesSection(context, myRecipes, isDark);
          spacing = 28;
          break;
        case DashboardWidget.savedRecipes:
          widget = _buildSavedRecipesSection(context, savedRecipes, isDark);
          spacing = 28;
          break;
        case DashboardWidget.recentRecipes:
          widget = _buildRecentRecipesSection(context, recentRecipes, isDark);
          spacing = 28;
          break;
        case DashboardWidget.myBasket:
          widget = _buildMyBasketSection(context, cartIngredients, uniqueIngredients, isDark);
          spacing = 28;
          break;
      }
      
      if (widget != null) {
        if (widgets.isNotEmpty) {
          widgets.add(SizedBox(height: spacing));
        } else {
          widgets.add(const SizedBox(height: 12));
        }
        widgets.add(widget);
      }
    }
    
    if (widgets.isNotEmpty) {
      widgets.add(const SizedBox(height: 32));
    }
    
    return widgets;
  }

  // 프로필 섹션
  Widget _buildProfileSection(bool isDark, ProfileProvider profileProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // 아바타
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF3B3B38)
                  : const Color(0xFFE8EEF9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: profileProvider.profileImagePath != null
                ? ClipOval(
                    child: Image.file(
                      File(profileProvider.profileImagePath!),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text(
                            '👨‍🍳',
                            style: TextStyle(fontSize: 48),
                          ),
                        );
                      },
                    ),
                  )
                : const Center(
                    child: Text(
                      '👨‍🍳',
                      style: TextStyle(fontSize: 48),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            profileProvider.nickname,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profileProvider.statusMessage,
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? Colors.white.withOpacity(0.6)
                  : Colors.grey[600],
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }

  // 나의 레시피 섹션
  Widget _buildMyRecipesSection(BuildContext context, List<Recipe> recipes, bool isDark) {
    return _buildFloatingCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '나의 레시피',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              TextButton(
                onPressed: () {
                  // 전체 보기 (추후 구현)
                },
                child: const Text(
                  '전체 보기',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFFFF775E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (recipes.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      '📝',
                      style: TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '아직 등록한 레시피가 없어요',
                      style: TextStyle(
                        color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...recipes.map((recipe) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _RecipePreviewCard(
                    recipe: recipe,
                    isDark: isDark,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RecipeDetailScreen(recipe: recipe),
                        ),
                      );
                    },
                  ),
                )),
        ],
      ),
    );
  }

  // 저장한 레시피 섹션
  Widget _buildSavedRecipesSection(BuildContext context, List<Recipe> recipes, bool isDark) {
    return _buildFloatingCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '저장한 레시피',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          if (recipes.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      '❤️',
                      style: TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '저장한 레시피가 없어요',
                      style: TextStyle(
                        color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _SavedRecipeCard(
                      recipe: recipe,
                      isDark: isDark,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RecipeDetailScreen(recipe: recipe),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // 최근 본 레시피 섹션
  Widget _buildRecentRecipesSection(BuildContext context, List<Recipe> recipes, bool isDark) {
    return _buildFloatingCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '최근 본 레시피',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          if (recipes.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      '👀',
                      style: TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '최근 본 레시피가 없어요',
                      style: TextStyle(
                        color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SizedBox(
              height: 140,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  final recipe = recipes[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _RecentRecipeCard(
                      recipe: recipe,
                      isDark: isDark,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RecipeDetailScreen(recipe: recipe),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // 나의 장바구니 섹션
  Widget _buildMyBasketSection(
    BuildContext context,
    List<Ingredient> cartItems,
    List<Ingredient> previewItems,
    bool isDark,
  ) {
    return _buildFloatingCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '나의 장바구니',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
              Text(
                '${cartItems.length}개',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (cartItems.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      '🛒',
                      style: TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '장바구니가 비어있어요',
                      style: TextStyle(
                        color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                // 재료 미리보기
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: previewItems.map((ingredient) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            ingredient.emoji,
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                // 장바구니로 이동 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF775E),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      '장바구니로 이동',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // 계정 & 환경설정 섹션
  Widget _buildAccountSettingsSection(BuildContext context, bool isDark) {
    final settingsItems = [
      _SettingItem(
        icon: Icons.person_outline,
        title: '프로필 수정',
        onTap: () {},
      ),
      _SettingItem(
        icon: Icons.notifications_outlined,
        title: '알림 설정',
        onTap: () {},
      ),
      _SettingItem(
        icon: Icons.language_outlined,
        title: '언어 설정',
        onTap: () {},
      ),
      _SettingItem(
        icon: Icons.dark_mode_outlined,
        title: '다크모드',
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SettingsScreen(),
            ),
          );
        },
      ),
      _SettingItem(
        icon: Icons.help_outline,
        title: '문의하기',
        onTap: () {},
      ),
      _SettingItem(
        icon: Icons.logout,
        title: '로그아웃',
        onTap: () {},
        isDestructive: true,
      ),
    ];

    return _buildFloatingCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '계정 & 환경설정',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 16),
          ...settingsItems.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    item.icon,
                    size: 22,
                    color: item.isDestructive
                        ? Colors.red[400]
                        : (isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]),
                  ),
                  title: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: item.isDestructive
                          ? Colors.red[400]
                          : (isDark ? Colors.white : const Color(0xFF1A1A1A)),
                    ),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400],
                  ),
                  onTap: item.onTap,
                ),
                if (index < settingsItems.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200],
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  // Floating Card 공통 위젯
  Widget _buildFloatingCard({required Widget child, bool isDark = false}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

// 레시피 미리보기 카드
class _RecipePreviewCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final bool isDark;

  const _RecipePreviewCard({
    required this.recipe,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // 이미지
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: recipe.imageUrl != null
                  ? Image.network(
                      recipe.imageUrl!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80,
                          height: 80,
                          color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                          child: Icon(
                            Icons.image_outlined,
                            color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400],
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                      child: Icon(
                        Icons.image_outlined,
                        color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400],
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            // 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    recipe.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: isDark ? Colors.white.withOpacity(0.5) : Colors.grey[500]!,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.cookingTimeMinutes ?? 0}분',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.restaurant_outlined,
                        size: 14,
                        color: isDark ? Colors.white.withOpacity(0.5) : Colors.grey[500]!,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.ingredients.length}개 재료',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 저장한 레시피 카드
class _SavedRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final bool isDark;

  const _SavedRecipeCard({
    required this.recipe,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: recipe.imageUrl != null
                  ? Image.network(
                      recipe.imageUrl!,
                      width: 160,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 160,
                          height: 120,
                          color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                          child: Icon(
                            Icons.image_outlined,
                            color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400],
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 160,
                      height: 120,
                      color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                      child: Icon(
                        Icons.image_outlined,
                        color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400],
                      ),
                    ),
            ),
            // 정보
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 12,
                        color: isDark ? Colors.white.withOpacity(0.5) : Colors.grey[500]!,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.cookingTimeMinutes ?? 0}min',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.local_fire_department_outlined,
                        size: 12,
                        color: isDark ? Colors.white.withOpacity(0.5) : Colors.grey[500]!,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.calories ?? 0}kcal',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 최근 본 레시피 카드
class _RecentRecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final bool isDark;

  const _RecentRecipeCard({
    required this.recipe,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 110,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: recipe.imageUrl != null
                  ? Image.network(
                      recipe.imageUrl!,
                      width: 110,
                      height: 90,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 110,
                          height: 90,
                          color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                          child: Icon(
                            Icons.image_outlined,
                            size: 32,
                            color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400],
                          ),
                        );
                      },
                    )
                  : Container(
                      width: 110,
                      height: 90,
                      color: isDark ? const Color(0xFF3B3B38) : const Color(0xFFE8EEF9),
                      child: Icon(
                        Icons.image_outlined,
                        size: 32,
                        color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400],
                      ),
                    ),
            ),
            // 제목
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                recipe.title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 설정 항목 모델
class _SettingItem {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  _SettingItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });
}
