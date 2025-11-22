import 'ingredient.dart';
import 'cooking_step.dart';

class Recipe {
  final String id;
  final String title;
  final String description;
  final List<Ingredient> ingredients;
  final String instructions;
  final List<CookingStep> steps;
  final String? imageUrl;
  final int? cookingTimeMinutes; // 조리시간 (분)
  final int? calories; // 칼로리
  final int? servings; // 인분
  final DateTime createdAt;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.steps,
    this.imageUrl,
    this.cookingTimeMinutes,
    this.calories,
    this.servings,
    required this.createdAt,
  });

  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<Ingredient>? ingredients,
    String? instructions,
    List<CookingStep>? steps,
    String? imageUrl,
    int? cookingTimeMinutes,
    int? calories,
    int? servings,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      ingredients: ingredients ?? this.ingredients,
      instructions: instructions ?? this.instructions,
      steps: steps ?? this.steps,
      imageUrl: imageUrl ?? this.imageUrl,
      cookingTimeMinutes: cookingTimeMinutes ?? this.cookingTimeMinutes,
      calories: calories ?? this.calories,
      servings: servings ?? this.servings,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'instructions': instructions,
      'steps': steps.map((s) => s.toJson()).toList(),
      'imageUrl': imageUrl,
      'cookingTimeMinutes': cookingTimeMinutes,
      'calories': calories,
      'servings': servings,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      ingredients: (json['ingredients'] as List)
          .map((i) => Ingredient.fromJson(i as Map<String, dynamic>))
          .toList(),
      instructions: json['instructions'] as String,
      steps: json['steps'] != null
          ? (json['steps'] as List)
              .map((s) => CookingStep.fromJson(s as Map<String, dynamic>))
              .toList()
          : [],
      imageUrl: json['imageUrl'] as String?,
      cookingTimeMinutes: json['cookingTimeMinutes'] as int?,
      calories: json['calories'] as int?,
      servings: json['servings'] as int?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

