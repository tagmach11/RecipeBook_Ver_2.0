import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/theme_provider.dart';
import '../models/recipe.dart';
import 'recipe_detail_screen.dart';
import 'search_screen.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedCategoryIndex = 0;
  String _viewMode = 'card'; // 'card' or 'grid'

  final List<String> _categories = [
    '한식',
    '중식',
    '일식',
    '양식',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        
        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
          body: SafeArea(
            child: Consumer<RecipeProvider>(
              builder: (context, recipeProvider, child) {
                final recipes = recipeProvider.recipes;

                return Column(
                  children: [
                    // 상단 바
                    _buildTopBar(isDark),
                    // 상단 카테고리 메뉴
                    _buildCategoryMenu(isDark),
                    // 메인 Highlight 카드
                    Expanded(
                      child: recipes.isEmpty
                          ? _buildEmptyState(isDark)
                          : _buildMainContent(_getRecipesByCategory(recipes), isDark),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  // 카테고리별 레시피 필터링
  List<Recipe> _getRecipesByCategory(List<Recipe> allRecipes) {
    // 카테고리별 레시피 매핑
    final categoryMap = {
      0: ['김치찌개', '비빔밥', '불고기', '된장찌개', '떡볶이'], // 한식
      1: ['짜장면', '탕수육', '마파두부', '짬뽕'], // 중식
      2: ['초밥', '돈까스', '우동', '라멘'], // 일식
      3: ['크림 파스타', '스테이크', '피자', '시저 샐러드'], // 양식
    };
    
    final categoryTitles = categoryMap[_selectedCategoryIndex] ?? [];
    if (categoryTitles.isEmpty) return allRecipes;
    
    return allRecipes.where((recipe) {
      return categoryTitles.any((title) => recipe.title.contains(title));
    }).toList();
  }

  // 상단 카테고리 메뉴
  Widget _buildCategoryMenu(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
      child: Row(
        children: List.generate(
          _categories.length,
          (index) => _buildCategoryItem(index, isDark),
        ),
      ),
    );
  }

  Widget _buildCategoryItem(int index, bool isDark) {
    final isSelected = _selectedCategoryIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategoryIndex = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 32), // 가로 간격
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 선택된 항목 위에 작은 '●' 점 표시
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(bottom: 8, right: 6),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF775E), // 오렌지 계열 포인트 컬러
                    shape: BoxShape.circle,
                  ),
                ),
              )
            else
              const SizedBox(width: 12), // 비선택 시 공간 확보
            // 텍스트
            Text(
              _categories[index],
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w300,
                color: isSelected
                    ? (isDark ? Colors.white : const Color(0xFF1A1A1A)) // 선택: 진한 컬러
                    : (isDark ? Colors.white.withOpacity(0.4) : const Color(0xFF7A7A7A).withOpacity(0.4)), // 비선택: 40% opacity
                letterSpacing: 0.3,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 상단 바
  Widget _buildTopBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 40, 40, 0), // 자연스러운 여백
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end, // 오른쪽 정렬
        children: [
          // 검색 아이콘
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2B2B28) : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.search,
                size: 18,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SearchScreen()),
                );
              },
              padding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(width: 10), // 컴팩트한 간격
          // 메뉴(Grid) 아이콘
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2B2B28) : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(
                _viewMode == 'card' ? Icons.grid_view : Icons.view_carousel,
                size: 18,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
              onPressed: () {
                setState(() {
                  _viewMode = _viewMode == 'card' ? 'grid' : 'card';
                });
              },
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  // 메인 콘텐츠 (애니메이션 적용)
  Widget _buildMainContent(List<Recipe> recipes, bool isDark) {
    if (recipes.isEmpty) return _buildEmptyState(isDark);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          ),
        );
      },
      child: _viewMode == 'card'
          ? PageView.builder(
              key: ValueKey<int>(_selectedCategoryIndex),
              controller: PageController(viewportFraction: 1.0),
              physics: const ClampingScrollPhysics(),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                return _buildHighlightCard(recipes[index], isDark);
              },
            )
          : _buildGridView(recipes, isDark),
    );
  }

  // 그리드 뷰
  Widget _buildGridView(List<Recipe> recipes, bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.68,
        ),
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          return _buildGridCard(recipes[index], isDark);
        },
      ),
    );
  }

  // 그리드 카드
  Widget _buildGridCard(Recipe recipe, bool isDark) {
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 이미지
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              child: recipe.imageUrl != null
                  ? Image.network(
                      recipe.imageUrl!,
                      width: double.infinity,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 120,
                          color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                          child: Icon(Icons.image_outlined, size: 40, color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]),
                        );
                      },
                    )
                  : Container(
                      width: double.infinity,
                      height: 120,
                      color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                      child: Icon(Icons.image_outlined, size: 40, color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]),
                    ),
            ),
            // 정보
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      recipe.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // 카테고리
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _getCategory(recipe.title),
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[700]!,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // 정보칩
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _InfoChip(
                          icon: Icons.timer_outlined,
                          text: '${recipe.cookingTimeMinutes ?? 0}분',
                          isDark: isDark,
                        ),
                        _InfoChip(
                          icon: Icons.local_fire_department_outlined,
                          text: '${recipe.calories ?? 0}kcal',
                          isDark: isDark,
                        ),
                        if (recipe.servings != null)
                          _InfoChip(
                            icon: Icons.person_outline,
                            text: '${recipe.servings}인',
                            isDark: isDark,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCategory(String title) {
    if (['김치찌개', '비빔밥', '불고기', '된장찌개', '떡볶이'].any((t) => title.contains(t))) {
      return '한식';
    } else if (['짜장면', '탕수육', '마파두부', '짬뽕'].any((t) => title.contains(t))) {
      return '중식';
    } else if (['초밥', '돈까스', '우동', '라멘'].any((t) => title.contains(t))) {
      return '일식';
    } else if (['파스타', '스테이크', '피자', '샐러드'].any((t) => title.contains(t))) {
      return '양식';
    }
    return '기타';
  }

  // Highlight 카드
  Widget _buildHighlightCard(Recipe recipe, bool isDark) {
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
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Stack(
          children: [
            // 메인 카드 (크기 더 줄임)
            Container(
              padding: const EdgeInsets.all(18), // padding 더 줄임
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9), // 파스텔 연파랑·연보라톤
                borderRadius: BorderRadius.circular(24), // 둥근 모서리도 줄임
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 28,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 음식 사진 (카드 안에 배치, 크기 키움)
                Container(
                  width: double.infinity,
                  height: 280, // 이미지 크기 더 키움
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 24,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: recipe.imageUrl != null
                        ? Image.network(
                            recipe.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                _buildPlaceholderImage(recipe, isDark),
                          )
                        : _buildPlaceholderImage(recipe, isDark),
                  ),
                ),
                // 작은 텍스트 (12px, 얇고 작게) - 카테고리별로 표시
                Text(
                  _getCategory(recipe.title),
                  style: TextStyle(
                    fontSize: 11, // 더 작게
                    fontWeight: FontWeight.w200,
                    color: isDark ? Colors.white.withOpacity(0.5) : Colors.grey[600]!.withOpacity(0.7),
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 5),
                // 큰 두꺼운 텍스트 (제목은 thin, 타이틀은 bold로 분리)
                Text(
                  recipe.title,
                  style: TextStyle(
                    fontSize: 28, // 제목 크기 증가
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                    letterSpacing: -0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                // 재료 개수와 인분 정보
                Row(
                  children: [
                    // 재료 개수
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.restaurant_outlined,
                            size: 16,
                            color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${recipe.ingredients.length}개 재료',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 인분 정보
                    if (recipe.servings != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 16,
                              color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${recipe.servings}인분',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // 짧은 설명 (작은 line-height)
                Text(
                  recipe.description.isNotEmpty
                      ? recipe.description
                      : 'Delicious and healthy recipe with fresh ingredients.',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[700]!.withOpacity(0.8),
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          // 좋아요 버튼 (떠 있는 원형 섀도우 버튼, 그림자 강화)
          Positioned(
            bottom: 18,
            right: 18,
            child: GestureDetector(
              onTap: () {
                // 좋아요 기능 (추후 구현)
              },
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2B2B28) : Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18), // opacity 증가
                      blurRadius: 35, // blur 증가
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.favorite_border,
                  size: 20,
                  color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildPlaceholderImage(Recipe recipe, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  const Color(0xFF2B2B28),
                  const Color(0xFF1A1A18),
                ]
              : [
                  const Color(0xFFFFE7C5),
                  const Color(0xFFFFF4E9),
                ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              recipe.ingredients.isNotEmpty
                  ? recipe.ingredients[0].emoji
                  : '🍽️',
              style: const TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 12),
            Text(
              recipe.title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 빈 상태
  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '🍽️',
            style: const TextStyle(fontSize: 80),
          ),
          const SizedBox(height: 24),
          Text(
            'No recipes yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w300,
              color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            ),
          ),
        ],
      ),
    );
  }
}

// 정보칩 위젯
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const _InfoChip({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
