import 'package:serverpod/serverpod.dart';

// ============================================================
// API Request/Response Models
// ============================================================

class AnalyzeImageRequest extends Serializable {
  final String userId;
  final List<int> imageBytes;

  AnalyzeImageRequest({required this.userId, required this.imageBytes});

  @override
  Map<String, dynamic> toJson() => {'userId': userId, 'imageBytes': imageBytes};
}

class DetectedIngredient extends Serializable {
  final int ingredientId;
  final String name;
  final String category;
  final double confidence;
  final String? matchedColor;
  final String unit;
  final double detectedAmount;

  DetectedIngredient({
    required this.ingredientId,
    required this.name,
    required this.category,
    required this.confidence,
    this.matchedColor,
    this.unit = 'g',
    this.detectedAmount = 100.0,
  });

  @override
  Map<String, dynamic> toJson() => {
        'ingredientId': ingredientId,
        'name': name,
        'category': category,
        'confidence': confidence,
        'matchedColor': matchedColor,
        'unit': unit,
        'detectedAmount': detectedAmount,
      };
}

class AnalyzeImageResult extends Serializable {
  final bool success;
  final List<DetectedIngredient> ingredients;
  final String? errorMessage;
  final String analysisSummary;

  AnalyzeImageResult({
    required this.success,
    required this.ingredients,
    this.errorMessage,
    required this.analysisSummary,
  });

  @override
  Map<String, dynamic> toJson() => {
        'success': success,
        'ingredients': ingredients.map((i) => i.toJson()).toList(),
        'errorMessage': errorMessage,
        'analysisSummary': analysisSummary,
      };
}

class RecipeMatchResult extends Serializable {
  final int recipeId;
  final String name;
  final String description;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int totalTimeMinutes;
  final int matchCount;
  final int totalIngredients;
  final double matchPercentage;
  final List<Map<String, dynamic>> matchedIngredients;
  final List<Map<String, dynamic>> missingIngredients;
  final int? caloriesPerServing;
  final double? proteinPerServing;
  final double? carbsPerServing;
  final double? fatPerServing;
  final String? imageUrl;
  final List<String> tags;
  final double rating;

  RecipeMatchResult({
    required this.recipeId,
    required this.name,
    required this.description,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.totalTimeMinutes,
    required this.matchCount,
    required this.totalIngredients,
    required this.matchPercentage,
    required this.matchedIngredients,
    required this.missingIngredients,
    this.caloriesPerServing,
    this.proteinPerServing,
    this.carbsPerServing,
    this.fatPerServing,
    this.imageUrl,
    required this.tags,
    this.rating = 0.0,
  });

  @override
  Map<String, dynamic> toJson() => {
        'recipeId': recipeId,
        'name': name,
        'description': description,
        'difficulty': difficulty,
        'prepTimeMinutes': prepTimeMinutes,
        'cookTimeMinutes': cookTimeMinutes,
        'totalTimeMinutes': totalTimeMinutes,
        'matchCount': matchCount,
        'totalIngredients': totalIngredients,
        'matchPercentage': matchPercentage,
        'matchedIngredients': matchedIngredients,
        'missingIngredients': missingIngredients,
        'caloriesPerServing': caloriesPerServing,
        'proteinPerServing': proteinPerServing,
        'carbsPerServing': carbsPerServing,
        'fatPerServing': fatPerServing,
        'imageUrl': imageUrl,
        'tags': tags,
        'rating': rating,
      };
}

class GetRecipesByIngredientsRequest extends Serializable {
  final List<int> ingredientIds;
  final int? limit;
  final int? offset;

  GetRecipesByIngredientsRequest({required this.ingredientIds, this.limit, this.offset});

  @override
  Map<String, dynamic> toJson() => {
        'ingredientIds': ingredientIds,
        'limit': limit,
        'offset': offset,
      };
}

class GetRecipesByIngredientsResult extends Serializable {
  final bool success;
  final List<RecipeMatchResult> recipes;
  final int totalCount;
  final String? errorMessage;

  GetRecipesByIngredientsResult({
    required this.success,
    required this.recipes,
    required this.totalCount,
    this.errorMessage,
  });

  @override
  Map<String, dynamic> toJson() => {
        'success': success,
        'recipes': recipes.map((r) => r.toJson()).toList(),
        'totalCount': totalCount,
        'errorMessage': errorMessage,
      };
}

class PantryItem extends Serializable {
  final int? id;
  final int ingredientId;
  final String ingredientName;
  final String category;
  final double quantity;
  final String unit;
  final DateTime? expiryDate;

  PantryItem({
    this.id,
    required this.ingredientId,
    required this.ingredientName,
    required this.category,
    required this.quantity,
    required this.unit,
    this.expiryDate,
  });

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'ingredientId': ingredientId,
        'ingredientName': ingredientName,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiryDate?.toIso8601String(),
      };
}

class AddIngredientRequest extends Serializable {
  final String userId;
  final int ingredientId;
  final double quantity;
  final String unit;
  final DateTime? expiryDate;

  AddIngredientRequest({
    required this.userId,
    required this.ingredientId,
    required this.quantity,
    required this.unit,
    this.expiryDate,
  });

  @override
  Map<String, dynamic> toJson() => {
        'userId': userId,
        'ingredientId': ingredientId,
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiryDate?.toIso8601String(),
      };
}

class ApiResponse extends Serializable {
  final bool success;
  final String message;

  ApiResponse({required this.success, required this.message});

  @override
  Map<String, dynamic> toJson() => {'success': success, 'message': message};
}

class RecipeDetailResult extends Serializable {
  final bool success;
  final Map<String, dynamic>? recipe;
  final String? errorMessage;

  RecipeDetailResult({required this.success, this.recipe, this.errorMessage});

  @override
  Map<String, dynamic> toJson() => {'success': success, 'recipe': recipe, 'errorMessage': errorMessage};
}

class MealPlanEntry extends Serializable {
  final int? id;
  final DateTime weekStartDate;
  final int dayOfWeek;
  final String mealType;
  final int? recipeId;
  final String? recipeName;

  MealPlanEntry({
    this.id,
    required this.weekStartDate,
    required this.dayOfWeek,
    required this.mealType,
    this.recipeId,
    this.recipeName,
  });

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'weekStartDate': weekStartDate.toIso8601String(),
        'dayOfWeek': dayOfWeek,
        'mealType': mealType,
        'recipeId': recipeId,
        'recipeName': recipeName,
      };
}

class MealPlanWeekResult extends Serializable {
  final bool success;
  final List<MealPlanEntry> meals;
  final DateTime weekStartDate;
  final String? errorMessage;

  MealPlanWeekResult({
    required this.success,
    required this.meals,
    required this.weekStartDate,
    this.errorMessage,
  });

  @override
  Map<String, dynamic> toJson() => {
        'success': success,
        'meals': meals.map((m) => m.toJson()).toList(),
        'weekStartDate': weekStartDate.toIso8601String(),
        'errorMessage': errorMessage,
      };
}

class GroceryListItem extends Serializable {
  final int? id;
  final int? ingredientId;
  final String name;
  final String amount;
  final bool checked;

  GroceryListItem({this.id, this.ingredientId, required this.name, required this.amount, this.checked = false});

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'ingredientId': ingredientId,
        'name': name,
        'amount': amount,
        'checked': checked,
      };
}

class GroceryListResult extends Serializable {
  final bool success;
  final int? listId;
  final String name;
  final List<GroceryListItem> items;
  final DateTime createdAt;
  final String? errorMessage;

  GroceryListResult({
    required this.success,
    this.listId,
    required this.name,
    required this.items,
    required this.createdAt,
    this.errorMessage,
  });

  @override
  Map<String, dynamic> toJson() => {
        'success': success,
        'listId': listId,
        'name': name,
        'items': items.map((i) => i.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'errorMessage': errorMessage,
      };
}

class FavoriteResult extends Serializable {
  final bool success;
  final bool isFavorite;
  final String message;

  FavoriteResult({required this.success, required this.isFavorite, required this.message});

  @override
  Map<String, dynamic> toJson() => {'success': success, 'isFavorite': isFavorite, 'message': message};
}

class SimpleRecipe extends Serializable {
  final int id;
  final String name;
  final String description;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int? caloriesPerServing;
  final double? rating;
  final String? imageUrl;
  final List<String> tags;

  SimpleRecipe({
    required this.id,
    required this.name,
    required this.description,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    this.caloriesPerServing,
    this.rating,
    this.imageUrl,
    required this.tags,
  });

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'difficulty': difficulty,
        'prepTimeMinutes': prepTimeMinutes,
        'cookTimeMinutes': cookTimeMinutes,
        'caloriesPerServing': caloriesPerServing,
        'rating': rating,
        'imageUrl': imageUrl,
        'tags': tags,
      };
}

class SearchRecipesResult extends Serializable {
  final bool success;
  final List<SimpleRecipe> recipes;
  final int totalCount;
  final String? errorMessage;

  SearchRecipesResult({
    required this.success,
    required this.recipes,
    required this.totalCount,
    this.errorMessage,
  });

  @override
  Map<String, dynamic> toJson() => {
        'success': success,
        'recipes': recipes.map((r) => r.toJson()).toList(),
        'totalCount': totalCount,
        'errorMessage': errorMessage,
      };
}
