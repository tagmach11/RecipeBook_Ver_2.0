import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/recipe_provider.dart';
import '../providers/theme_provider.dart';
import '../models/recipe.dart';
import '../models/ingredient.dart';
import '../models/cooking_step.dart';
import '../utils/ingredient_icons.dart';
import '../theme/app_theme.dart';
import 'dart:io';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<Ingredient> _ingredients = [];
  final List<CookingStep> _steps = [];
  String? _selectedCategory;
  String? _selectedImagePath;
  File? _selectedImageFile;

  final List<String> _categories = ['한식', '중식', '일식', '양식'];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addIngredient() {
    showDialog(
      context: context,
      builder: (context) => _AddIngredientDialog(
        onAdd: (ingredient) {
          setState(() {
            _ingredients.add(ingredient);
          });
        },
      ),
    );
  }

  void _removeIngredient(int index) {
    setState(() {
      _ingredients.removeAt(index);
    });
  }

  void _addStep() {
    setState(() {
      final newStepNumber = _steps.isEmpty ? 1 : _steps.map((s) => s.stepNumber).reduce((a, b) => a > b ? a : b) + 1;
      _steps.add(CookingStep(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        stepNumber: newStepNumber,
        description: '',
      ));
    });
  }

  void _removeStep(int index) {
    setState(() {
      _steps.removeAt(index);
      _reorderStepNumbers();
    });
  }

  void _reorderStepNumbers() {
    for (int i = 0; i < _steps.length; i++) {
      _steps[i] = _steps[i].copyWith(stepNumber: i + 1);
    }
  }

  void _updateStep(int index, CookingStep updatedStep) {
    setState(() {
      _steps[index] = updatedStep;
    });
  }

  Future<void> _selectImage() async {
    final ImagePicker picker = ImagePicker();
    
    // 갤러리에서 선택할지 카메라로 촬영할지 선택
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('갤러리에서 선택'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('카메라로 촬영'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('취소'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImageFile = File(image.path);
          _selectedImagePath = image.path;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('이미지 선택 중 오류가 발생했습니다: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Recipe _buildPreviewRecipe() {
    final validSteps = _steps.where((s) => s.description.trim().isNotEmpty).toList();
    return Recipe(
      id: 'preview',
      title: _titleController.text.isEmpty ? '레시피 제목' : _titleController.text,
      description: _descriptionController.text.isEmpty 
          ? '레시피 설명을 입력해주세요' 
          : _descriptionController.text,
      ingredients: _ingredients,
      instructions: '',
      steps: validSteps,
      imageUrl: _selectedImagePath,
      createdAt: DateTime.now(),
    );
  }

  void _showPreview() {
    final previewRecipe = _buildPreviewRecipe();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _RecipePreviewScreen(
          recipe: previewRecipe,
          imageFile: _selectedImageFile,
        ),
      ),
    );
  }

  void _saveRecipe() {
    if (_formKey.currentState!.validate() && _ingredients.isNotEmpty && _selectedCategory != null) {
      final validSteps = _steps.where((s) => s.description.trim().isNotEmpty).toList();
      
      final recipe = Recipe(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        description: _descriptionController.text,
        ingredients: _ingredients,
        instructions: '',
        steps: validSteps,
        imageUrl: _selectedImagePath,
        createdAt: DateTime.now(),
      );

      Provider.of<RecipeProvider>(context, listen: false).addRecipe(recipe);

      // 폼 초기화
      _titleController.clear();
      _descriptionController.clear();
      setState(() {
        _ingredients.clear();
        _steps.clear();
        _selectedCategory = null;
        _selectedImagePath = null;
        _selectedImageFile = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('레시피가 등록되었습니다! 🎉'),
          backgroundColor: Color(0xFFFF775E),
        ),
      );
    } else if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('최소 1개 이상의 재료를 추가해주세요.'),
          backgroundColor: Colors.red,
        ),
      );
    } else if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('카테고리를 선택해주세요.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        
        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA), // 배경 컬러
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, size: 20),
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: TextButton(
                  onPressed: _showPreview,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    '미리보기',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              ),
            ],
          ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 100), // 하단 저장 버튼 공간 확보
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // 요리 정보 입력 섹션
              _buildInfoCard(isDark),
              const SizedBox(height: 28),
              // 재료 등록 섹션
              _buildIngredientsSection(isDark),
              const SizedBox(height: 28),
              // 조리 과정 섹션
              _buildStepsSection(isDark),
            ],
          ),
        ),
      ),
      // 하단 저장 버튼
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A18) : const Color(0xFFFAFAFA),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF775E),
                  const Color(0xFFFF8A6B),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF775E).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _saveRecipe,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: const Text(
                '레시피 저장',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ),
        );
      },
    );
  }

  // 요리 정보 입력 카드
  Widget _buildInfoCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(26),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 제목 라벨
          Text(
            '제목',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            ),
          ),
          const SizedBox(height: 10),
          // 요리 이름
          TextFormField(
            controller: _titleController,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              letterSpacing: -0.5,
            ),
            decoration: InputDecoration(
              hintText: '',
              border: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark 
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark 
                      ? Colors.white.withOpacity(0.2)
                      : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
                  color: isDark 
                      ? Colors.white.withOpacity(0.4)
                      : Colors.grey[500]!,
                  width: 1.5,
                ),
              ),
              contentPadding: EdgeInsets.zero,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return '요리 이름을 입력해주세요';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          // 카테고리 선택
          Text(
            '카테고리',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _categories.map((category) {
              final isSelected = _selectedCategory == category;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = isSelected ? null : category;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFFF775E)
                        : (isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.5)),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFFFF775E)
                          : (isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Text(
                    category,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.white : (isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          // 이미지 업로드 박스
          Text(
            '대표 이미지',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: _selectImage,
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                  style: BorderStyle.solid,
                  width: 1.5,
                ),
              ),
              child: _selectedImageFile != null
                  ? Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.file(
                            _selectedImageFile!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        // 변경 버튼
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              '변경',
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark ? Colors.white : Colors.grey[700]!,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 28,
                            color: isDark ? Colors.white.withOpacity(0.5) : Colors.grey[500]!,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '이미지 업로드',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '탭하여 이미지를 선택하세요',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // 재료 등록 섹션
  Widget _buildIngredientsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '재료',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
            ),
            const Spacer(),
            // + 버튼
            GestureDetector(
              onTap: _addIngredient,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFF775E),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF775E).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_ingredients.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2B2B28) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Column(
                children: [
                  Text(
                    '🥘',
                    style: TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '재료를 추가해주세요',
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
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: _ingredients.length,
            itemBuilder: (context, index) {
              return _IngredientChipCard(
                ingredient: _ingredients[index],
                onRemove: () => _removeIngredient(index),
                isDark: isDark,
              );
            },
          ),
      ],
    );
  }

  // 조리 과정 섹션
  Widget _buildStepsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '조리 과정',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
          ),
        ),
        const SizedBox(height: 16),
        if (_steps.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2B2B28) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Column(
                children: [
                  Text(
                    '👨‍🍳',
                    style: TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '조리 과정을 추가해주세요',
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
          ..._steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _StepCard(
                step: step,
                onUpdate: (updatedStep) => _updateStep(index, updatedStep),
                onRemove: () => _removeStep(index),
                isDark: isDark,
              ),
            );
          }),
        const SizedBox(height: 12),
        // + Add Step 버튼
        Center(
          child: GestureDetector(
            onTap: _addStep,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.add,
                    size: 18,
                    color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Add Step',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// 재료 칩 카드
class _IngredientChipCard extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onRemove;
  final bool isDark;

  const _IngredientChipCard({
    required this.ingredient,
    required this.onRemove,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2B2B28) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ingredient.emoji,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(height: 8),
                Text(
                  ingredient.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${ingredient.quantity} ${ingredient.unit}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          // 삭제 버튼
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.red[700],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 스텝 카드
class _StepCard extends StatefulWidget {
  final CookingStep step;
  final Function(CookingStep) onUpdate;
  final VoidCallback onRemove;
  final bool isDark;

  const _StepCard({
    required this.step,
    required this.onUpdate,
    required this.onRemove,
    required this.isDark,
  });

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  late TextEditingController _descriptionController;
  late TextEditingController _tipController;
  late TextEditingController _timerMinutesController;
  late TextEditingController _timerSecondsController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.step.description);
    _tipController = TextEditingController(text: widget.step.tip ?? '');
    _timerMinutesController = TextEditingController(
      text: widget.step.timerSeconds != null ? '${widget.step.timerSeconds! ~/ 60}' : '',
    );
    _timerSecondsController = TextEditingController(
      text: widget.step.timerSeconds != null ? '${widget.step.timerSeconds! % 60}' : '',
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _tipController.dispose();
    _timerMinutesController.dispose();
    _timerSecondsController.dispose();
    super.dispose();
  }

  void _updateStep() {
    final minutes = int.tryParse(_timerMinutesController.text) ?? 0;
    final seconds = int.tryParse(_timerSecondsController.text) ?? 0;
    final timerSeconds = minutes * 60 + seconds;
    
    widget.onUpdate(widget.step.copyWith(
      description: _descriptionController.text,
      tip: _tipController.text.isEmpty ? null : _tipController.text,
      timerSeconds: timerSeconds > 0 ? timerSeconds : null,
    ));
  }

  void _showTimerDialog() {
    final isDark = widget.isDark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true, // 키보드가 올라올 때 자동 조정
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom, // 키보드 높이만큼 패딩
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2B2B28) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
            // 헤더
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '타이머 설정',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[600]!,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // 분/초 입력
            Row(
              children: [
                // 분 입력
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '분',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextField(
                          controller: _timerMinutesController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]!,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // 콜론
                Padding(
                  padding: const EdgeInsets.only(top: 32),
                  child: Text(
                    ':',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // 초 입력
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '초',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TextField(
                          controller: _timerSecondsController,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                          ),
                          decoration: InputDecoration(
                            hintText: '0',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]!,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // 확인 버튼
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _updateStep();
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF8F66),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  '확인',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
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
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Step 번호 pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF775E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Step ${widget.step.stepNumber}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFF775E),
                  ),
                ),
              ),
              const Spacer(),
              // 타이머 버튼
              if (widget.step.timerSeconds != null && widget.step.timerSeconds! > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: widget.isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.step.timerFormatted,
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.timer_outlined, size: 18, color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!),
                onPressed: _showTimerDialog,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(Icons.close, size: 18, color: widget.isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!),
                onPressed: widget.onRemove,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 스텝 설명 입력
          TextField(
            controller: _descriptionController,
            onChanged: (_) => _updateStep(),
            decoration: InputDecoration(
              hintText: '조리 과정을 설명해주세요',
              hintStyle: TextStyle(
                fontSize: 14,
                color: widget.isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            maxLines: 3,
            style: TextStyle(
              fontSize: 14,
              color: widget.isDark ? Colors.white : const Color(0xFF1A1A1A),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          // 팁 서브 카드
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _tipController,
              onChanged: (_) => _updateStep(),
              decoration: InputDecoration(
                hintText: '팁 (선택)',
                hintStyle: TextStyle(
                  fontSize: 12,
                  color: widget.isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                prefixIcon: Icon(
                  Icons.lightbulb_outline,
                  size: 16,
                  color: widget.isDark ? Colors.white.withOpacity(0.5) : Colors.grey[500]!,
                ),
              ),
              maxLines: 2,
              style: TextStyle(
                fontSize: 12,
                color: widget.isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 재료 추가 다이얼로그
class _AddIngredientDialog extends StatefulWidget {
  final Function(Ingredient) onAdd;

  const _AddIngredientDialog({required this.onAdd});

  @override
  State<_AddIngredientDialog> createState() => _AddIngredientDialogState();
}

class _AddIngredientDialogState extends State<_AddIngredientDialog> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedEmoji = '🥘';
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
  void initState() {
    super.initState();
    _nameController.addListener(_updateEmoji);
  }

  void _updateEmoji() {
    setState(() {
      _selectedEmoji = IngredientIcons.getIcon(_nameController.text);
    });
  }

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

    final ingredient = Ingredient(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      emoji: _selectedEmoji,
      quantity: quantity,
      unit: _selectedUnit,
    );

    widget.onAdd(ingredient);
    Navigator.pop(context);

    // 폼 초기화
    _nameController.clear();
    _quantityController.clear();
    setState(() {
      _selectedUnit = '개';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2B2B28) : Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
            Text(
              _selectedEmoji,
              style: const TextStyle(fontSize: 64),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
              decoration: InputDecoration(
                labelText: '재료명',
                labelStyle: TextStyle(
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                ),
                hintText: '예: 양파, 마늘, 계란',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
                ),
                prefixIcon: Icon(
                  Icons.shopping_bag,
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFFFF775E) : Colors.grey[400]!,
                  ),
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            // 수량
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
              ),
              decoration: InputDecoration(
                labelText: '수량',
                labelStyle: TextStyle(
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                ),
                hintText: '1',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey[400]!,
                ),
                prefixIcon: Icon(
                  Icons.numbers,
                  color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: isDark ? Colors.white.withOpacity(0.2) : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide(
                    color: isDark ? const Color(0xFFFF775E) : Colors.grey[400]!,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 단위 선택
            Text(
              '단위',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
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
                              ? const Color(0xFFFF775E)
                              : (isDark ? const Color(0xFF1E1D1A) : Colors.grey[200]!),
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? null
                              : Border.all(
                                  color: isDark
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
                                  : (isDark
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
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      '취소',
                      style: TextStyle(
                        color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _addIngredient,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF775E),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      '추가',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// 미리보기 화면
class _RecipePreviewScreen extends StatelessWidget {
  final Recipe recipe;
  final File? imageFile;

  const _RecipePreviewScreen({
    required this.recipe,
    this.imageFile,
  });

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
              '미리보기',
              style: TextStyle(
                color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: true,
          ),
      body: CustomScrollView(
        slivers: [
          // 이미지 섹션
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(40),
                    bottomRight: Radius.circular(40),
                  ),
                  child: Container(
                    height: 330,
                    width: double.infinity,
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
                    child: imageFile != null
                        ? Image.file(
                            imageFile!,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: isDark ? const Color(0xFF2B2B28) : const Color(0xFFE8EEF9),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_outlined,
                                    size: 64,
                                    color: isDark ? Colors.white.withOpacity(0.3) : Colors.grey[400]!,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    '이미지를 추가해주세요',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
                // Floating Card
                Positioned(
                  bottom: -35,
                  left: 0,
                  right: 0,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2B2B28) : Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1A1A1A),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${recipe.ingredients.length} ingredients',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _MetricBubble(
                              icon: Icons.timer_outlined,
                              text: '${recipe.cookingTimeMinutes ?? 0} min',
                              isDark: isDark,
                            ),
                            _MetricBubble(
                              icon: Icons.person_outline,
                              text: '${recipe.servings ?? 1} serve',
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
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 설명
                  if (recipe.description.isNotEmpty) ...[
                    Text(
                      recipe.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey[700]!,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                  // 재료 섹션
                  if (recipe.ingredients.isNotEmpty) ...[
                    Text(
                      'Ingredients',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: recipe.ingredients.length,
                      itemBuilder: (context, index) {
                        final ingredient = recipe.ingredients[index];
                        final colors = isDark
                            ? [
                                Colors.white.withOpacity(0.1),
                                Colors.white.withOpacity(0.12),
                                Colors.white.withOpacity(0.1),
                                Colors.white.withOpacity(0.12),
                              ]
                            : [
                                const Color(0xFFFFF9C4),
                                const Color(0xFFE8F5E9),
                                const Color(0xFFFFE0E0),
                                const Color(0xFFE3F2FD),
                              ];
                        return Container(
                          decoration: BoxDecoration(
                            color: colors[index % colors.length],
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  ingredient.emoji,
                                  style: const TextStyle(fontSize: 24),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ingredient.name,
                                  style: TextStyle(
                                    fontSize: 12,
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
                                    fontSize: 10,
                                    color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey[600]!,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                  ],
                  // 조리 과정 섹션
                  if (recipe.steps.isNotEmpty) ...[
                    Text(
                      'Cooking instruction',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...recipe.steps.asMap().entries.map((entry) {
                      final index = entry.key;
                      final step = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Step ${step.stepNumber}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? const Color(0xFFFF8F66) : const Color(0xFFA36A3F),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        step.description,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: isDark ? Colors.white.withOpacity(0.8) : Colors.black87,
                                          height: 1.6,
                                        ),
                                      ),
                                      if (step.tip != null && step.tip!.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA).withOpacity(0.6),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Icon(
                                                Icons.lightbulb_outline,
                                                size: 16,
                                                color: isDark ? const Color(0xFFFF8F66) : Colors.orange[700]!,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  step.tip!,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                                                    fontStyle: FontStyle.italic,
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
                                if (step.timerSeconds != null && step.timerSeconds! > 0)
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.timer_outlined,
                                          size: 20,
                                          color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          step.timerFormatted,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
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
}

// 메트릭 버블 위젯
class _MetricBubble extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const _MetricBubble({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : const Color(0xFFF5F1EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white.withOpacity(0.7) : Colors.grey[700]!,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
