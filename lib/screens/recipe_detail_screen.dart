import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/recipe.dart';
import '../models/ingredient.dart';
import '../providers/cart_provider.dart';
import '../providers/theme_provider.dart';
import '../models/cooking_step.dart';
import '../theme/app_theme.dart';
import 'cooking_step_screen.dart';
import 'dart:async';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Map<String, Timer?> _activeTimers = {};
  Map<String, int> _remainingSeconds = {};
  bool _isFavorite = false;

  @override
  void dispose() {
    for (var timer in _activeTimers.values) {
      timer?.cancel();
    }
    super.dispose();
  }

  void _addAllIngredientsToCart() {
    Provider.of<CartProvider>(context, listen: false)
        .addMultipleToCart(widget.recipe.ingredients, widget.recipe.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('모든 재료가 장바구니에 추가되었습니다! 🛒'),
        backgroundColor: AppTheme.brownMedium,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _addIngredientToCart(Ingredient ingredient) {
    Provider.of<CartProvider>(context, listen: false)
        .addToCart(ingredient, widget.recipe.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${ingredient.name}이(가) 장바구니에 추가되었습니다! 🛒'),
        backgroundColor: AppTheme.brownMedium,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _startTimer(CookingStep step) {
    if (step.timerSeconds == null) return;

    final stepId = step.id;
    if (_activeTimers.containsKey(stepId)) {
      _activeTimers[stepId]?.cancel();
      _activeTimers.remove(stepId);
      _remainingSeconds.remove(stepId);
      setState(() {});
      return;
    }

    int remainingSeconds = step.timerSeconds!;
    _remainingSeconds[stepId] = remainingSeconds;
    
    _activeTimers[stepId] = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds > 0) {
        remainingSeconds--;
        _remainingSeconds[stepId] = remainingSeconds;
        setState(() {});
      } else {
        timer.cancel();
        _activeTimers.remove(stepId);
        _remainingSeconds.remove(stepId);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Step ${step.stepNumber} 타이머가 완료되었습니다! ⏰'),
            backgroundColor: AppTheme.brownMedium,
          ),
        );
      }
    });
    setState(() {});
  }

  String _getTimerDisplay(CookingStep step) {
    final stepId = step.id;
    if (!_activeTimers.containsKey(stepId)) {
      return step.timerFormatted;
    }
    final remaining = _remainingSeconds[stepId] ?? step.timerSeconds!;
    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Color _getIngredientChipColor(int index) {
    final colors = [
      const Color(0xFFFFF4E9), // 연크림
      const Color(0xFFFFF0D6), // 연노랑
      const Color(0xFFF5E6D3), // 연베이지
      const Color(0xFFFFE7C5), // 연오렌지
      const Color(0xFFF0E6D2), // 연황금
      const Color(0xFFFFF4E0), // 연아이보리
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        
        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA), // 홈 화면과 통일된 배경
          body: CustomScrollView(
            slivers: [
          // Stack 구조: 이미지 + Floating Card
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none, // ★ 중요: 겹치는 카드가 잘리지 않음
              children: [
                // 상단 음식 사진
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  child: Container(
                    height: 330, // ★ 반드시 충분한 높이 확보
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFFFE7C5),
                          const Color(0xFFFFF4E9),
                        ],
                      ),
                    ),
                    child: Image.network(
                      widget.recipe.imageUrl ?? 
                      'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=800&q=80',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: const Color(0xFFFFE7C5),
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              color: AppTheme.brownMedium,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          _buildPlaceholderImage(isDark),
                    ),
                  ),
                ),
                // 상단 버튼들
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // 뒤로가기 버튼
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Navigator.pop(context),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.arrow_back_ios_new,
                                  size: 18,
                                  color: isDark ? Colors.white : AppTheme.brownMedium,
                                ),
                              ),
                            ),
                          ),
                          // 좋아요 버튼
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _isFavorite = !_isFavorite;
                                });
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                                  size: 20,
                                  color: _isFavorite 
                                      ? Colors.red[400] 
                                      : (isDark ? Colors.white.withOpacity(0.7) : Colors.grey[600]!),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Floating card - 이미지 위에 겹치게
                Positioned(
                  bottom: -80, // ★ 겹치게 보이도록 음수 마진
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2B2B28) : Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 20,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 레시피 이름
                        Text(
                          widget.recipe.title,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        // 재료 개수
                        Text(
                          '${widget.recipe.ingredients.length}개 재료',
                          style: TextStyle(
                            fontSize: 15,
                            color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // 메트릭 정보 (아이콘 + 텍스트)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (widget.recipe.cookingTimeMinutes != null)
                              _MetricBubble(
                                icon: Icons.timer_outlined,
                                value: '${widget.recipe.cookingTimeMinutes}분',
                                isDark: isDark,
                              ),
                            if (widget.recipe.servings != null)
                              _MetricBubble(
                                icon: Icons.people_outline,
                                value: '${widget.recipe.servings}인분',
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
          // 본문 내용
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 재료 섹션
                  Text(
                    '재료',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 재료칩 그리드 (4개씩)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: widget.recipe.ingredients.length,
                    itemBuilder: (context, index) {
                      final ingredient = widget.recipe.ingredients[index];
                      return _IngredientChip(
                        ingredient: ingredient,
                        color: _getIngredientChipColor(index),
                        onAdd: () => _addIngredientToCart(ingredient),
                        isDark: isDark,
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  // 전체 담기 버튼
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _addAllIngredientsToCart,
                      icon: const Icon(Icons.shopping_cart, size: 18),
                      label: const Text(
                        '전체 담기',
                        style: TextStyle(fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.brownMedium,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),

                  // 조리 과정 섹션
                  if (widget.recipe.steps.isNotEmpty) ...[
                    const SizedBox(height: 40),
                    Text(
                      '조리 과정',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...widget.recipe.steps.asMap().entries.map((entry) {
                      final index = entry.key;
                      final step = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _StepCard(
                          step: step,
                          stepIndex: index,
                          timerDisplay: _getTimerDisplay(step),
                          isTimerActive: _activeTimers.containsKey(step.id),
                          onTimerTap: () => _startTimer(step),
                          onStepTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CookingStepScreen(
                                  recipe: widget.recipe,
                                  initialStepIndex: index,
                                ),
                              ),
                            );
                          },
                          isDark: isDark,
                        ),
                      );
                    }),
                  ],

                  // 추가 설명
                  if (widget.recipe.instructions.isNotEmpty) ...[
                    const SizedBox(height: 40),
                    Text(
                      '추가 설명',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.recipe.instructions,
                      style: TextStyle(
                        fontSize: 15,
                        color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[800]!,
                        height: 1.6,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderImage(bool isDark) {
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
              widget.recipe.ingredients.isNotEmpty
                  ? widget.recipe.ingredients[0].emoji
                  : '🍽️',
              style: const TextStyle(fontSize: 100),
            ),
            const SizedBox(height: 16),
            Text(
              widget.recipe.title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 메트릭 버블 (아이콘 + 텍스트) - 작은 pill 형태
class _MetricBubble extends StatelessWidget {
  final IconData icon;
  final String value;
  final bool isDark;

  const _MetricBubble({
    required this.icon,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA), // 파스텔 베이지 배경
        borderRadius: BorderRadius.circular(20), // pill 형태
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isDark ? const Color(0xFFFF8F66) : AppTheme.brownMedium,
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// 파스텔 컬러 재료칩
class _IngredientChip extends StatelessWidget {
  final Ingredient ingredient;
  final Color color;
  final VoidCallback onAdd;
  final bool isDark;

  const _IngredientChip({
    required this.ingredient,
    required this.color,
    required this.onAdd,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Container(
                    height: 28,
                    alignment: Alignment.center,
                    child: Text(
                      ingredient.emoji,
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.0,
                      ),
                      textHeightBehavior: const TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ingredient.name,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${ingredient.quantity} ${ingredient.unit}',
                  style: TextStyle(
                    fontSize: 9,
                    color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // 우측 상단 + 버튼
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: onAdd,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppTheme.brownMedium,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.add,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 텍스트 기반 스텝 아이템
// Dribbble 스타일 스텝 카드
class _StepCard extends StatelessWidget {
  final CookingStep step;
  final int stepIndex;
  final String timerDisplay;
  final bool isTimerActive;
  final VoidCallback onTimerTap;
  final VoidCallback onStepTap;
  final bool isDark;

  const _StepCard({
    required this.step,
    required this.stepIndex,
    required this.timerDisplay,
    required this.isTimerActive,
    required this.onTimerTap,
    required this.onStepTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onStepTap,
      child: Container(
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 헤더 + 타이머
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step 번호 pill
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF775E).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Step ${step.stepNumber}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFF775E),
                    ),
                  ),
                ),
                const Spacer(),
                // 타이머 버튼
                if (step.timerSeconds != null && step.timerSeconds! > 0)
                  GestureDetector(
                    onTap: onTimerTap,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isTimerActive
                            ? Colors.red[50]
                            : const Color(0xFFF5F1EA).withOpacity(0.6),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (isTimerActive
                                    ? Colors.red[200]!
                                    : Colors.grey[300]!)
                                .withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 18,
                            color: isTimerActive
                                ? Colors.red[700]
                                : Colors.grey[700],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            timerDisplay,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              color: isTimerActive
                                  ? Colors.red[700]
                                  : (isDark ? Colors.white.withOpacity(0.6) : Colors.grey[700]!),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // 설명 텍스트
            Text(
              step.description,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                height: 1.6,
                fontWeight: FontWeight.w400,
              ),
            ),
            // 팁
            if (step.tip != null && step.tip!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFFFF4E8).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: isDark ? const Color(0xFFFF8F66) : Colors.orange[600]!,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        step.tip!,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
