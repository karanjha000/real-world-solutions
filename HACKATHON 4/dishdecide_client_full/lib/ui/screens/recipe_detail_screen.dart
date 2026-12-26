import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/api/dishdecide_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;

  const RecipeDetailScreen({super.key, required this.recipeId});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final DishDecideService _service = DishDecideService();
  Map<String, dynamic>? _recipe;
  bool _isLoading = true;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadRecipe();
  }

  Future<void> _loadRecipe() async {
    final recipe = await _service.getRecipeDetail(widget.recipeId);
    final favs = await _service.getFavorites();
    setState(() {
      _recipe = recipe;
      _isFavorite = favs.contains(widget.recipeId);
      _isLoading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    final result = await _service.toggleFavorite(widget.recipeId);
    if (result) setState(() => _isFavorite = !_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoading ? 'Recipe' : _recipe?['name'] ?? 'Recipe', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border), onPressed: _toggleFavorite),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recipe == null
              ? const Center(child: Text('Recipe not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nutrition summary
                      Row(
                        children: [
                          _buildNutritionCard(Icons.local_fire_department, '${_recipe!['caloriesPerServing'] ?? 0}', 'Calories'),
                          const SizedBox(width: 8),
                          _buildNutritionCard(Icons.fitness_center, '${_recipe!['proteinPerServing'] ?? 0}g', 'Protein'),
                          const SizedBox(width: 8),
                          _buildNutritionCard(Icons.grain, '${_recipe!['carbsPerServing'] ?? 0}g', 'Carbs'),
                          const SizedBox(width: 8),
                          _buildNutritionCard(Icons.water_drop, '${_recipe!['fatPerServing'] ?? 0}g', 'Fat'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Meta info
                      Row(
                        children: [
                          Chip(label: Text(_recipe!['difficulty'] ?? 'easy', style: const TextStyle(fontSize: 12))),
                          const SizedBox(width: 8),
                          Chip(label: Text(_recipe!['cuisine'] ?? 'international', style: const TextStyle(fontSize: 12))),
                          const SizedBox(width: 8),
                          Chip(label: Text('${_recipe!['prepTimeMinutes'] ?? 0}+${_recipe!['cookTimeMinutes'] ?? 0} min', style: const TextStyle(fontSize: 12))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(_recipe!['description'] ?? '', style: const TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
                      const SizedBox(height: 20),
                      const Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...((_recipe!['ingredients'] as List<dynamic>?) ?? []).map((ing) {
                        final req = ing['required'] ?? true;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(req ? Icons.check_circle : Icons.remove_circle_outline, size: 20, color: req ? AppTheme.successColor : AppTheme.textSecondary),
                              const SizedBox(width: 12),
                              Expanded(child: Text('${ing['amount']} ${ing['name']}', style: const TextStyle(fontSize: 15))),
                            ],
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 20),
                      const Text('Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...((_recipe!['instructions'] as List<dynamic>?) ?? []).asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(14)),
                                child: Center(child: Text('${entry.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(entry.value, style: const TextStyle(fontSize: 15))),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildNutritionCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Icon(icon, color: AppTheme.primaryColor, size: 24),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.textPrimary)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}
