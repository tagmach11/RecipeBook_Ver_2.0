class Ingredient {
  final String id;
  final String name;
  final String emoji;
  final double quantity;
  final String unit;
  final String? recipeId; // 어느 레시피에서 추가되었는지

  Ingredient({
    required this.id,
    required this.name,
    required this.emoji,
    required this.quantity,
    required this.unit,
    this.recipeId,
  });

  Ingredient copyWith({
    String? id,
    String? name,
    String? emoji,
    double? quantity,
    String? unit,
    String? recipeId,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      recipeId: recipeId ?? this.recipeId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'quantity': quantity,
      'unit': unit,
      'recipeId': recipeId,
    };
  }

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] as String,
      name: json['name'] as String,
      emoji: json['emoji'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      recipeId: json['recipeId'] as String?,
    );
  }
}

