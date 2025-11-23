import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/theme_provider.dart';
import '../models/recipe.dart';
import '../utils/korean_initial_search.dart';
import 'recipe_detail_screen.dart';
import 'dart:collection';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Recipe> _searchResults = [];
  bool _isSearching = false;
  List<String> _recentSearches = [];
  List<String> _recommendedSearches = ['김치찌개', '비빔밥', '짜장면', '초밥', '파스타'];
  String _viewMode = 'grid'; // 'grid' or 'list'

  @override
  void initState() {
    super.initState();
    _loadRecentSearches();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        setState(() {
          _isSearching = true;
        });
      }
    });
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _loadRecentSearches() {
    // 최근 검색어 로드 (실제로는 SharedPreferences 사용)
    setState(() {
      _recentSearches = ['김치찌개', '비빔밥', '짜장면'];
    });
  }

  void _saveRecentSearch(String query) {
    if (query.trim().isEmpty) return;
    
    setState(() {
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
      if (_recentSearches.length > 10) {
        _recentSearches = _recentSearches.take(10).toList();
      }
    });
  }

  void _deleteRecentSearch(String query) {
    setState(() {
      _recentSearches.remove(query);
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    
    // 빈 검색 시 전체 레시피 표시
    if (query.trim().isEmpty) {
      _performSearch('');
      return;
    }

    _performSearch(query);
  }

  void _performSearch(String query) {
    final recipeProvider = Provider.of<RecipeProvider>(context, listen: false);
    final allRecipes = recipeProvider.recipes;

    // 빈 검색 시 전체 레시피 반환
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = allRecipes;
        _isSearching = false;
      });
      return;
    }

    final trimmedQuery = query.trim();
    
    // 검색 결과를 점수와 함께 수집
    final List<({Recipe recipe, double score})> scoredResults = [];
    
    for (var recipe in allRecipes) {
      double score = 0.0;
      bool matched = false;
      
      // 1. 제목 정확한 일치 (최고 우선순위)
      if (recipe.title == trimmedQuery) {
        score = 100.0;
        matched = true;
      }
      // 2. 제목 시작 부분 일치
      else if (recipe.title.startsWith(trimmedQuery)) {
        score = 80.0;
        matched = true;
      }
      // 3. 제목 포함 (부분 일치)
      else if (recipe.title.contains(trimmedQuery)) {
        score = 60.0;
        matched = true;
      }
      // 4. 초성 검색 (제목만, 시작 부분만 매칭) - 한 글자 검색은 제외
      else if (trimmedQuery.length > 1 && _matchesInitialsStrict(recipe.title, trimmedQuery)) {
        score = 40.0;
        matched = true;
      }
      // 5. 설명 포함 (낮은 우선순위) - 한 글자 검색은 제외
      else if (trimmedQuery.length > 1 && recipe.description.contains(trimmedQuery)) {
        score = 20.0;
        matched = true;
      }
      // 6. 재료명 포함 (가장 낮은 우선순위) - 한 글자 검색은 제외
      else if (trimmedQuery.length > 1) {
        for (var ingredient in recipe.ingredients) {
          if (ingredient.name.contains(trimmedQuery)) {
            score = 10.0;
            matched = true;
            break;
          }
        }
      }
      
      if (matched) {
        scoredResults.add((recipe: recipe, score: score));
      }
    }
    
    // 점수 순으로 정렬 (높은 점수 우선)
    scoredResults.sort((a, b) => b.score.compareTo(a.score));
    
    // 레시피만 추출
    final results = scoredResults.map((item) => item.recipe).toList();

    setState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }
  
  // 엄격한 초성 검색 (시작 부분만 매칭)
  bool _matchesInitialsStrict(String text, String query) {
    if (query.isEmpty || text.isEmpty) return false;
    
    // 쿼리를 초성으로 변환 (한글 문자인 경우 초성 추출)
    final queryInitials = KoreanInitialSearch.getInitials(query);
    
    // 쿼리가 초성 문자로만 구성되어 있는지 확인
    final initialChars = ['ㄱ', 'ㄲ', 'ㄴ', 'ㄷ', 'ㄸ', 'ㄹ', 'ㅁ', 'ㅂ', 'ㅃ', 'ㅅ', 'ㅆ', 'ㅇ', 'ㅈ', 'ㅉ', 'ㅊ', 'ㅋ', 'ㅌ', 'ㅍ', 'ㅎ'];
    final queryChars = query.split('');
    final isPureInitialQuery = queryChars.every((char) => initialChars.contains(char));
    
    // 순수 초성 쿼리이거나, 한글 문자를 초성으로 변환한 경우
    final finalQueryInitials = isPureInitialQuery ? query : queryInitials;
    
    if (finalQueryInitials.isEmpty) return false;
    
    // 텍스트의 초성 추출
    final textInitials = KoreanInitialSearch.getInitials(text);
    
    // 시작 부분만 매칭 (정확히 시작하는 경우만)
    if (textInitials.length < finalQueryInitials.length) return false;
    return textInitials.substring(0, finalQueryInitials.length) == finalQueryInitials;
  }

  void _onSearchSubmitted(String query) {
    if (query.trim().isNotEmpty) {
      _saveRecentSearch(query);
      _performSearch(query);
      _focusNode.unfocus();
    }
  }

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
            title: _buildSearchBar(isDark),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear, size: 20),
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchResults = [];
                  _isSearching = true;
                });
              },
            ),
          if (_searchResults.isNotEmpty)
            IconButton(
              icon: Icon(
                _viewMode == 'grid' ? Icons.view_list : Icons.grid_view,
                size: 20,
              ),
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              onPressed: () {
                setState(() {
                  _viewMode = _viewMode == 'grid' ? 'list' : 'grid';
                });
              },
            ),
        ],
      ),
      body: _searchController.text.trim().isEmpty && !_isSearching
          ? _buildSearchSuggestions(isDark)
          : _buildSearchResults(isDark),
        );
      },
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        onSubmitted: _onSearchSubmitted,
        autofocus: true,
        decoration: InputDecoration(
          hintText: '레시피를 검색하세요',
          hintStyle: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
            fontWeight: FontWeight.w300,
          ),
          prefixIcon: Icon(
            Icons.search,
            size: 20,
            color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[500]!,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.white : const Color(0xFF1A1A1A),
        ),
      ),
    );
  }

  Widget _buildSearchSuggestions(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 최근 검색어
          if (_recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '최근 검색',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _recentSearches.clear();
                    });
                  },
                  child: Text(
                    '전체 삭제',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[500]!,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches.map((search) {
                return _SearchChip(
                  text: search,
                  onTap: () {
                    _searchController.text = search;
                    _onSearchSubmitted(search);
                  },
                  onDelete: () => _deleteRecentSearch(search),
                  isDark: isDark,
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
          ],
          // 추천 검색어
          Text(
            '추천 검색어',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recommendedSearches.map((search) {
              return _SearchChip(
                text: search,
                onTap: () {
                  _searchController.text = search;
                  _onSearchSubmitted(search);
                },
                showDelete: false,
                isDark: isDark,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(bool isDark) {
    if (_isSearching) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFFF775E),
        ),
      );
    }

    // 빈 검색 시 전체 레시피 표시
    if (_searchController.text.trim().isEmpty) {
      if (_searchResults.isEmpty) {
        return _buildSearchSuggestions(isDark);
      }
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '전체 레시피',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.grey[700]!,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _viewMode == 'grid'
                  ? _buildGridView(isDark)
                  : _buildListView(isDark),
            ),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return _buildNoResults();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '검색 결과 (${_searchResults.length}개)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.grey[700]!,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _viewMode == 'grid'
                ? _buildGridView(isDark)
                : _buildListView(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildGridView(bool isDark) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.68, // 카드 높이에 맞게 조정
      ),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return _RecipeCard(
          recipe: _searchResults[index],
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecipeDetailScreen(recipe: _searchResults[index]),
              ),
            );
          },
          isDark: isDark,
        );
      },
    );
  }

  Widget _buildListView(bool isDark) {
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _RecipeListCard(
            recipe: _searchResults[index],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RecipeDetailScreen(recipe: _searchResults[index]),
                ),
              );
            },
            isDark: isDark,
          ),
        );
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F1EA).withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off,
              size: 64,
              color: Color(0xFFA36A3F),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '검색 결과가 없습니다',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '다른 검색어를 입력해보세요',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[500],
              fontWeight: FontWeight.w300,
            ),
          ),
        ],
      ),
    );
  }
}

// 검색 칩 위젯
class _SearchChip extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final bool showDelete;
  final bool isDark;

  const _SearchChip({
    required this.text,
    required this.onTap,
    this.onDelete,
    this.showDelete = true,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2B2B28) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
                fontWeight: FontWeight.w400,
              ),
            ),
            if (showDelete && onDelete != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[400]!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// 레시피 카드 (그리드 뷰)
class _RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final bool isDark;

  const _RecipeCard({
    required this.recipe,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
                        ),
                        _InfoChip(
                          icon: Icons.local_fire_department_outlined,
                          text: '${recipe.calories ?? 0}kcal',
                        ),
                        _InfoChip(
                          icon: Icons.person_outline,
                          text: '${recipe.servings ?? 1}인',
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
}

// 레시피 리스트 카드 (리스트 뷰)
class _RecipeListCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final bool isDark;

  const _RecipeListCard({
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
        child: Row(
          children: [
            // 이미지
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: recipe.imageUrl != null
                  ? Image.network(
                      recipe.imageUrl!,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 100,
                          color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                          child: Icon(Icons.image_outlined, color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]),
                        );
                      },
                    )
                  : Container(
                      width: 100,
                      height: 100,
                      color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                      child: Icon(Icons.image_outlined, color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]),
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
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.timer_outlined,
                        text: '${recipe.cookingTimeMinutes ?? 0}분',
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.local_fire_department_outlined,
                        text: '${recipe.calories ?? 0}kcal',
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.person_outline,
                        text: '${recipe.servings ?? 1}인',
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

// 정보칩 위젯
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F1EA).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: Colors.grey[700],
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

