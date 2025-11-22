import 'package:flutter/foundation.dart';
import '../models/ingredient.dart';

class CartProvider with ChangeNotifier {
  List<Ingredient> _cartItems = [];

  List<Ingredient> get cartItems => List.unmodifiable(_cartItems);

  void addToCart(Ingredient ingredient, String? recipeId) {
    // recipeId를 포함한 새 재료 생성
    final ingredientWithRecipe = ingredient.copyWith(
      recipeId: recipeId,
      id: '${DateTime.now().millisecondsSinceEpoch}_${ingredient.id}',
    );

    // 같은 재료가 이미 있으면 수량 합치기
    final existingIndex = _cartItems.indexWhere(
      (item) => item.name == ingredient.name && item.unit == ingredient.unit,
    );

    if (existingIndex >= 0) {
      _cartItems[existingIndex] = _cartItems[existingIndex].copyWith(
        quantity: _cartItems[existingIndex].quantity + ingredient.quantity,
      );
    } else {
      _cartItems.add(ingredientWithRecipe);
    }
    notifyListeners();
  }

  void addMultipleToCart(List<Ingredient> ingredients, String? recipeId) {
    for (var ingredient in ingredients) {
      addToCart(ingredient, recipeId);
    }
  }

  void removeFromCart(String id) {
    _cartItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  void updateQuantity(String id, double quantity) {
    final index = _cartItems.indexWhere((item) => item.id == id);
    if (index >= 0) {
      _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }
}

