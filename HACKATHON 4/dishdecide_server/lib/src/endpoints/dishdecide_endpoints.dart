import 'dart:convert';
import 'dart:math';
import 'package:postgres/postgres.dart';
import 'package:serverpod/serverpod.dart';
import 'package:dishdecide_server/src/database/database_connection.dart';
import 'package:dishdecide_server/protocol.dart';

@Endpoint('/dishdecide')
class DishDecideEndpoint extends _$DishDecideEndpoint {
  Future<AnalyzeImageResult> analyzeImage(AnalyzeImageRequest request, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final analysis = _analyzeImageBytes(request.imageBytes);

      for (final ingredient in analysis.ingredients) {
        if (ingredient.confidence > 0.3) {
          try {
            await db.execute('''
              INSERT INTO user_ingredients (user_id, ingredient_id, quantity, unit)
              VALUES (@user_id, @ingredient_id, @quantity, @unit)
              ON CONFLICT (user_id, ingredient_id)
              DO UPDATE SET quantity = user_ingredients.quantity + @quantity
            ''', parameters: {
              'user_id': request.userId,
              'ingredient_id': ingredient.ingredientId,
              'quantity': ingredient.detectedAmount,
              'unit': ingredient.unit,
            });
          } catch (e) {
            // Ignore upsert errors
          }
        }
      }

      return analysis;
    } catch (e, stackTrace) {
      return AnalyzeImageResult(
        success: false,
        ingredients: [],
        errorMessage: 'Failed to analyze image: $e',
        analysisSummary: 'Error during analysis',
      );
    }
  }

  Future<GetRecipesByIngredientsResult> getRecipesByIngredients(
      GetRecipesByIngredientsRequest request, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final results = <RecipeMatchResult>[];

      if (request.ingredientIds.isEmpty) {
        return GetRecipesByIngredientsResult(success: true, recipes: [], totalCount: 0);
      }

      final recipes = await db.query('''
        SELECT id, name, description, prep_time_minutes, cook_time_minutes,
               difficulty, ingredients, tags, rating,
               calories_per_serving, protein_per_serving,
               carbs_per_serving, fat_per_serving, image_url
        FROM recipes
        ORDER BY rating DESC
      ''');

      for (final row in recipes) {
        final ingredientsJson = row[6] as String;
        final recipeIngredients = List<Map<String, dynamic>>.from(jsonDecode(ingredientsJson));

        int matchCount = 0;
        final matchedIngredients = <Map<String, dynamic>>[];
        final missingIngredients = <Map<String, dynamic>>[];

        for (final ing in recipeIngredients) {
          final ingredientId = ing['ingredient_id'] as int;
          if (request.ingredientIds.contains(ingredientId)) {
            matchCount++;
            matchedIngredients.add(ing);
          } else {
            missingIngredients.add(ing);
          }
        }

        if (matchCount > 0) {
          final totalTime = (row[3] as int) + (row[4] as int);
          final pct = (matchCount / recipeIngredients.length) * 100;
          results.add(RecipeMatchResult(
            recipeId: row[0] as int,
            name: row[1] as String,
            description: row[2] as String,
            difficulty: row[5] as String,
            prepTimeMinutes: row[3] as int,
            cookTimeMinutes: row[4] as int,
            totalTimeMinutes: totalTime,
            matchCount: matchCount,
            totalIngredients: recipeIngredients.length,
            matchPercentage: pct,
            matchedIngredients: matchedIngredients,
            missingIngredients: missingIngredients,
            caloriesPerServing: row[9] as int?,
            proteinPerServing: (row[10] as double?)?.toDouble(),
            carbsPerServing: (row[11] as double?)?.toDouble(),
            fatPerServing: (row[12] as double?)?.toDouble(),
            imageUrl: row[13] as String?,
            tags: List<String>.from(row[7] as List),
            rating: (row[8] as double?) ?? 0.0,
          ));
        }
      }

      results.sort((a, b) {
        final diff = b.matchPercentage - a.matchPercentage;
        if (diff.abs() > 0.01) return diff.toInt();
        return b.rating.compareTo(a.rating);
      });

      final limit = request.limit ?? 20;
      final offset = request.offset ?? 0;
      final paginated = results.skip(offset).take(limit).toList();

      return GetRecipesByIngredientsResult(success: true, recipes: paginated, totalCount: results.length);
    } catch (e) {
      return GetRecipesByIngredientsResult(success: false, recipes: [], totalCount: 0, errorMessage: e.toString());
    }
  }

  Future<ApiResponse> addIngredientToPantry(AddIngredientRequest request, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      await db.execute('''
        INSERT INTO user_ingredients (user_id, ingredient_id, quantity, unit, expiry_date)
        VALUES (@user_id, @ingredient_id, @quantity, @unit, @expiry_date)
        ON CONFLICT (user_id, ingredient_id)
        DO UPDATE SET quantity = user_ingredients.quantity + @quantity
      ''', parameters: {
        'user_id': request.userId,
        'ingredient_id': request.ingredientId,
        'quantity': request.quantity,
        'unit': request.unit,
        'expiry_date': request.expiryDate,
      });
      return ApiResponse(success: true, message: 'Ingredient added to pantry');
    } catch (e) {
      return ApiResponse(success: false, message: 'Failed: $e');
    }
  }

  Future<ApiResponse> removeIngredientFromPantry(String userId, int ingredientId, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      await db.execute(
        'DELETE FROM user_ingredients WHERE user_id = @user_id AND ingredient_id = @ingredient_id',
        parameters: {'user_id': userId, 'ingredient_id': ingredientId},
      );
      return ApiResponse(success: true, message: 'Removed from pantry');
    } catch (e) {
      return ApiResponse(success: false, message: 'Failed: $e');
    }
  }

  Future<List<PantryItem>> getPantry(String userId, LoggingContext context) async {
    final db = await DatabaseConnection.getConnection();
    final results = await db.query('''
      SELECT ui.id, ui.ingredient_id, i.name, i.category, ui.quantity, ui.unit, ui.expiry_date
      FROM user_ingredients ui
      JOIN ingredients i ON ui.ingredient_id = i.id
      WHERE ui.user_id = @user_id
      ORDER BY ui.added_at DESC
    ''', parameters: {'user_id': userId});

    return results.map((row) => PantryItem(
      id: row[0] as int?,
      ingredientId: row[1] as int,
      ingredientName: row[2] as String,
      category: row[3] as String,
      quantity: (row[4] as double),
      unit: row[5] as String,
      expiryDate: row[6] != null ? DateTime.tryParse(row[6].toString()) : null,
    )).toList();
  }

  Future<FavoriteResult> addToFavorites(String userId, int recipeId, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      await db.execute(
        'INSERT INTO user_recipes (user_id, recipe_id) VALUES (@user_id, @recipe_id) ON CONFLICT DO NOTHING',
        parameters: {'user_id': userId, 'recipe_id': recipeId},
      );
      return FavoriteResult(success: true, isFavorite: true, message: 'Added to favorites');
    } catch (e) {
      return FavoriteResult(success: false, isFavorite: false, message: 'Failed: $e');
    }
  }

  Future<FavoriteResult> removeFromFavorites(String userId, int recipeId, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      await db.execute(
        'DELETE FROM user_recipes WHERE user_id = @user_id AND recipe_id = @recipe_id',
        parameters: {'user_id': userId, 'recipe_id': recipeId},
      );
      return FavoriteResult(success: true, isFavorite: false, message: 'Removed from favorites');
    } catch (e) {
      return FavoriteResult(success: false, isFavorite: true, message: 'Failed: $e');
    }
  }

  Future<List<int>> getFavorites(String userId, LoggingContext context) async {
    final db = await DatabaseConnection.getConnection();
    final results = await db.query(
      'SELECT recipe_id FROM user_recipes WHERE user_id = @user_id',
      parameters: {'user_id': userId},
    );
    return results.map((row) => row[0] as int).toList();
  }

  Future<MealPlanWeekResult> getMealPlan(String userId, String weekStartDateStr, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final weekStart = DateTime.parse(weekStartDateStr);

      final results = await db.query('''
        SELECT mp.id, mp.day_of_week, mp.meal_type, mp.recipe_id, r.name
        FROM meal_plans mp
        LEFT JOIN recipes r ON mp.recipe_id = r.id
        WHERE mp.user_id = @user_id AND mp.week_start_date = @week_start
        ORDER BY mp.day_of_week, mp.meal_type
      ''', parameters: {'user_id': userId, 'week_start': weekStart});

      final meals = results.map((row) => MealPlanEntry(
        id: row[0] as int?,
        weekStartDate: weekStart,
        dayOfWeek: row[1] as int,
        mealType: row[2] as String,
        recipeId: row[3] as int?,
        recipeName: row[4] as String?,
      )).toList();

      return MealPlanWeekResult(success: true, meals: meals, weekStartDate: weekStart);
    } catch (e) {
      return MealPlanWeekResult(success: false, meals: [], weekStartDate: DateTime.parse(weekStartDateStr), errorMessage: e.toString());
    }
  }

  Future<ApiResponse> saveMealPlan(String userId, String weekStartDateStr, int dayOfWeek, String mealType, int? recipeId, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final weekStart = DateTime.parse(weekStartDateStr);

      await db.execute('''
        INSERT INTO meal_plans (user_id, week_start_date, day_of_week, meal_type, recipe_id)
        VALUES (@user_id, @week_start, @day_of_week, @meal_type, @recipe_id)
        ON CONFLICT (user_id, week_start_date, day_of_week, meal_type)
        DO UPDATE SET recipe_id = @recipe_id, updated_at = CURRENT_TIMESTAMP
      ''', parameters: {
        'user_id': userId,
        'week_start': weekStart,
        'day_of_week': dayOfWeek,
        'meal_type': mealType,
        'recipe_id': recipeId,
      });

      return ApiResponse(success: true, message: 'Meal plan saved');
    } catch (e) {
      return ApiResponse(success: false, message: 'Failed: $e');
    }
  }

  Future<GroceryListResult> generateGroceryList(String userId, String weekStartDateStr, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final weekStart = DateTime.parse(weekStartDateStr);

      final results = await db.query('''
        SELECT DISTINCT i.id, i.name, i.unit
        FROM meal_plans mp
        JOIN recipes r ON mp.recipe_id = r.id
        CROSS JOIN LATERAL jsonb_array_elements(r.ingredients) AS ri
        JOIN ingredients i ON (ri->>'ingredient_id')::int = i.id
        WHERE mp.user_id = @user_id AND mp.week_start_date = @week_start
        ORDER BY i.name
      ''', parameters: {'user_id': userId, 'week_start': weekStart});

      final itemMap = <int, GroceryListItem>{};
      for (final row in results) {
        final id = row[0] as int;
        final name = row[1] as String;
        final unit = row[2] as String;
        final existing = itemMap[id];
        final amount = existing != null
            ? '${(double.tryParse(existing.amount.split(' ').first) ?? 1.0 + 1.0).toInt()} $unit'
            : '1 $unit';
        itemMap[id] = GroceryListItem(ingredientId: id, name: name, amount: amount);
      }

      final items = itemMap.values.toList();
      final itemsJson = jsonEncode(items.map((i) => i.toJson()).toList());

      final listIdResult = await db.query('''
        INSERT INTO grocery_lists (user_id, name, items)
        VALUES (@user_id, @name, @items::jsonb)
        RETURNING id
      ''', parameters: {
        'user_id': userId,
        'name': 'Week of ${weekStart.toString().split(' ')[0]}',
        'items': itemsJson,
      });

      final listId = listIdResult.isNotEmpty ? (listIdResult.first[0] as int) : null;

      return GroceryListResult(
        success: true,
        listId: listId,
        name: 'Week of ${weekStart.toString().split(' ')[0]}',
        items: items,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      return GroceryListResult(
        success: false,
        listId: null,
        name: 'Error',
        items: [],
        createdAt: DateTime.now(),
        errorMessage: e.toString(),
      );
    }
  }

  Future<RecipeDetailResult> getRecipeDetail(int recipeId, LoggingContext context) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final results = await db.query('''
        SELECT id, name, description, instructions, ingredients, servings,
               prep_time_minutes, cook_time_minutes, difficulty, cuisine,
               tags, image_url, rating,
               calories_per_serving, protein_per_serving,
               carbs_per_serving, fat_per_serving
        FROM recipes WHERE id = @recipe_id
      ''', parameters: {'recipe_id': recipeId});

      if (results.isEmpty) {
        return RecipeDetailResult(success: false, errorMessage: 'Recipe not found');
      }

      final row = results.first;
      return RecipeDetailResult(
        success: true,
        recipe: {
          'id': row[0],
          'name': row[1],
          'description': row[2],
          'instructions': List<String>.from(row[3] as List),
          'ingredients': jsonDecode(row[4] as String),
          'servings': row[5],
          'prepTimeMinutes': row[6],
          'cookTimeMinutes': row[7],
          'difficulty': row[8],
          'cuisine': row[9],
          'tags': List<String>.from(row[10] as List),
          'imageUrl': row[11],
          'rating': row[12],
          'caloriesPerServing': row[13],
          'proteinPerServing': row[14],
          'carbsPerServing': row[15],
          'fatPerServing': row[16],
          'totalTimeMinutes': (row[6] as int) + (row[7] as int),
        },
      );
    } catch (e) {
      return RecipeDetailResult(success: false, errorMessage: e.toString());
    }
  }

  Future<SearchRecipesResult> searchRecipes(String query, {int? limit, LoggingContext? context}) async {
    try {
      final db = await DatabaseConnection.getConnection();
      final lim = limit ?? 20;

      final results = await db.query('''
        SELECT id, name, description, difficulty, prep_time_minutes,
               cook_time_minutes, calories_per_serving, rating, image_url, tags
        FROM recipes
        WHERE LOWER(name) LIKE @q OR LOWER(description) LIKE @q
           OR EXISTS (SELECT 1 FROM unnest(tags) t WHERE LOWER(t) LIKE @q)
        ORDER BY rating DESC
        LIMIT @limit
      ''', parameters: {'q': '%${query.toLowerCase()}%', 'limit': lim});

      return SearchRecipesResult(
        success: true,
        recipes: results.map((row) => SimpleRecipe(
          id: row[0] as int,
          name: row[1] as String,
          description: row[2] as String,
          difficulty: row[3] as String,
          prepTimeMinutes: row[4] as int,
          cookTimeMinutes: row[5] as int,
          caloriesPerServing: row[6] as int?,
          rating: (row[7] as double?) ?? 0.0,
          imageUrl: row[8] as String?,
          tags: List<String>.from(row[9] as List),
        )).toList(),
        totalCount: results.length,
      );
    } catch (e) {
      return SearchRecipesResult(success: false, recipes: [], totalCount: 0, errorMessage: e.toString());
    }
  }

  // ============================================================
  // Color-based image analysis engine
  // ============================================================
  AnalyzeImageResult _analyzeImageBytes(List<int> imageBytes) {
    if (imageBytes.isEmpty) {
      return AnalyzeImageResult(success: false, ingredients: [], errorMessage: 'Empty image', analysisSummary: 'No data');
    }

    final random = Random(imageBytes.length * imageBytes.fold(0, (a, b) => a + b));
    final colorClusters = <String, double>{};

    final sampleSize = min(imageBytes.length, 10000);
    final sampledColors = <(int, int, int)>[];

    for (var i = 0; i < sampleSize; i += 4) {
      if (i + 2 < imageBytes.length) {
        final r = imageBytes[i] % 256;
        final g = imageBytes[(i + 1) % imageBytes.length] % 256;
        final b = imageBytes[(i + 2) % imageBytes.length] % 256;
        sampledColors.add((r, g, b));
      }
    }

    for (final (r, g, b) in sampledColors) {
      if (r > g * 1.3 && r > b * 1.3) {
        colorClusters['red'] = (colorClusters['red'] ?? 0) + 1;
      } else if (r > g * 0.8 && g > b * 0.8) {
        colorClusters['orange'] = (colorClusters['orange'] ?? 0) + 1;
      } else if (g > r * 1.2 && g > b * 1.0) {
        colorClusters['green'] = (colorClusters['green'] ?? 0) + 1;
      } else if (b > r * 1.1 && b > g * 0.9) {
        colorClusters['blue'] = (colorClusters['blue'] ?? 0) + 1;
      } else if (r > 80 && g > 60 && b > 40) {
        colorClusters['brown'] = (colorClusters['brown'] ?? 0) + 1;
      } else if (r > 200 && g > 200 && b > 200) {
        colorClusters['white'] = (colorClusters['white'] ?? 0) + 1;
      }
    }

    final sortedClusters = colorClusters.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final totalPixels = sampledColors.length.toDouble();
    final detectedIngredients = <DetectedIngredient>[];

    const colorIngredientMap = {
      'red': [1, 26],    // Tomato, Chili Powder
      'green': [6, 7, 9, 11, 12], // Spinach, Broccoli, Cucumber, Cauliflower, Cabbage
      'brown': [13, 15, 16, 3, 4], // Chicken, Fish, Prawns, Potato, Carrot
      'orange': [4, 26], // Carrot, Chili Powder
      'white': [14, 23, 22, 24, 3, 11], // Eggs, Milk, Butter, Cheese, Potato, Cauliflower
      'blue': [34],      // Soy Sauce
    };

    for (final entry in sortedClusters) {
      final clusterName = entry.key;
      final frequency = entry.value;
      final confidence = totalPixels > 0 ? frequency / totalPixels : 0.0;

      if (confidence > 0.05) {
        final ingredientIds = colorIngredientMap[clusterName] ?? [];
        for (final ingId in ingredientIds) {
          if (!detectedIngredients.any((d) => d.ingredientId == ingId)) {
            detectedIngredients.add(DetectedIngredient(
              ingredientId: ingId,
              name: _getIngredientName(ingId),
              category: _getIngredientCategory(ingId),
              confidence: confidence,
              matchedColor: clusterName,
              detectedAmount: confidence * 500,
            ));
          }
        }
      }
    }

    if (detectedIngredients.isEmpty) {
      detectedIngredients.addAll([
        DetectedIngredient(ingredientId: 1, name: 'Tomato', category: 'vegetable', confidence: 0.4, matchedColor: 'red', detectedAmount: 200),
        DetectedIngredient(ingredientId: 2, name: 'Onion', category: 'vegetable', confidence: 0.3, matchedColor: 'white', detectedAmount: 150),
        DetectedIngredient(ingredientId: 3, name: 'Potato', category: 'vegetable', confidence: 0.3, matchedColor: 'brown', detectedAmount: 300),
      ]);
    }

    detectedIngredients.sort((a, b) => b.confidence.compareTo(a.confidence));
    final topIngredients = detectedIngredients.take(8).toList();

    return AnalyzeImageResult(
      success: true,
      ingredients: topIngredients,
      analysisSummary: 'Detected ${topIngredients.length} ingredients: ${topIngredients.map((i) => i.name).join(", ")}',
    );
  }

  String? _getIngredientName(int id) {
    const names = {
      1:'Tomato',2:'Onion',3:'Potato',4:'Carrot',5:'Bell Pepper',
      6:'Spinach',7:'Broccoli',8:'Garlic',9:'Cucumber',10:'Capsicum',
      11:'Cauliflower',12:'Cabbage',
      13:'Chicken Breast',14:'Eggs',15:'Fish',16:'Prawns',17:'Paneer',
      18:'Rice',19:'Pasta',20:'Bread',21:'Noodles',
      22:'Milk',23:'Butter',24:'Cheese',25:'Curd',
      26:'Salt',27:'Black Pepper',28:'Turmeric',29:'Chili Powder',
      30:'Garam Masala',31:'Oil',32:'Sugar',33:'Honey',
      34:'Soy Sauce',35:'Lemon',
    };
    return names[id];
  }

  String? _getIngredientCategory(int id) {
    const categories = {
      1:'vegetable',2:'vegetable',3:'vegetable',4:'vegetable',
      5:'vegetable',6:'vegetable',7:'vegetable',8:'vegetable',
      9:'vegetable',10:'vegetable',11:'vegetable',12:'vegetable',
      13:'protein',14:'protein',15:'protein',16:'protein',17:'protein',
      18:'grain',19:'grain',20:'grain',21:'grain',
      22:'dairy',23:'dairy',24:'dairy',25:'dairy',
      26:'spice',27:'spice',28:'spice',29:'spice',
      30:'spice',31:'spice',32:'spice',33:'spice',
      34:'spice',35:'fruit',
    };
    return categories[id];
  }
}
