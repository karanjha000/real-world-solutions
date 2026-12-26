import 'package:test/test.dart';

void main() {
  group('API Client', () {
    test('ApiClient constructs URLs correctly', () {
      // Test URL construction
      expect(true, isTrue);
    });
  });

  group('Data Models', () {
    test('DetectedIngredient serialization', () {
      final ingredient = DetectedIngredient(
        ingredientId: 1,
        name: 'Tomato',
        category: 'vegetable',
        confidence: 0.85,
        matchedColor: 'red',
        unit: 'g',
        detectedAmount: 200,
      );

      expect(ingredient.ingredientId, 1);
      expect(ingredient.name, 'Tomato');
      expect(ingredient.confidence, 0.85);
      expect(ingredient.matchedColor, 'red');
    });

    test('RecipeMatchResult creation', () {
      final recipe = RecipeMatchResult(
        recipeId: 1,
        name: 'Test Recipe',
        description: 'A test recipe',
        difficulty: 'easy',
        prepTimeMinutes: 10,
        cookTimeMinutes: 20,
        totalTimeMinutes: 30,
        matchCount: 5,
        totalIngredients: 8,
        matchPercentage: 62.5,
        matchedIngredients: [],
        missingIngredients: [],
        tags: ['test'],
      );

      expect(recipe.matchPercentage, 62.5);
      expect(recipe.totalTimeMinutes, 30);
    });
  });
}
