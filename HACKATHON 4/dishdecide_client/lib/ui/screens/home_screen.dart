import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/api/dishdecide_service.dart';
import '../core/models/models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DishDecideService _service = DishDecideService();
  List<RecipeMatchResult> _suggestedRecipes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  Future<void> _loadSuggestions() async {
    // Show popular/rated recipes as suggestions
    final recipes = await _service.getRecipesByIngredients([1, 2, 3, 6, 13, 14], limit: 10);
    setState(() {
      _suggestedRecipes = recipes;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.restaurant_menu, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(width: 8),
            const Text('DishDecide', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: RefreshIndicator(
        onRefresh: _loadSuggestions,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    Theme.of(context).colorScheme.primary,
                    Theme.of(context).colorScheme.secondary,
                  ]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('What\'s for dinner?', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text('Snap a photo of your fridge and get instant recipe ideas!', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9))),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.pushNamed(context, '/camera'),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Scan Fridge'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.secondary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Suggested Recipes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
              const SizedBox(height: 12),
              if (_isLoading)
                const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
              else
                ..._suggestedRecipes.map((recipe) => _buildRecipeCard(recipe)),
              const SizedBox(height: 16),
              Center(
                child: TextButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/search'),
                  icon: const Icon(Icons.search),
                  label: const Text('Search all recipes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeCard(RecipeMatchResult recipe) {
    final matchColor = recipe.matchPercentage >= 70
        ? AppTheme.successColor
        : recipe.matchPercentage >= 40
            ? AppTheme.accentColor
            : AppTheme.textSecondary;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/recipeDetail', arguments: recipe.recipeId),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(recipe.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: matchColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: matchColor),
                    ),
                    child: Text('${recipe.matchPercentage.toStringAsFixed(0)}% match', style: TextStyle(color: matchColor, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(recipe.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Chip(label: Text(recipe.difficulty, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                  const SizedBox(width: 8),
                  Icon(Icons.access_time, size: 14, color: Theme.of(context).colorScheme.secondary),
                  const SizedBox(width: 4),
                  Text('${recipe.totalTimeMinutes} min', style: const TextStyle(fontSize: 12)),
                  const SizedBox(width: 12),
                  Icon(Icons.local_fire_department, size: 14, color: Theme.of(context).colorScheme.secondary),
                  const SizedBox(width: 4),
                  Text('${recipe.caloriesPerServing ?? 0} cal', style: const TextStyle(fontSize: 12)),
                  const Spacer(),
                  Text('${recipe.matchCount}/${recipe.totalIngredients} ingredients', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                ],
              ),
              if (recipe.missingIngredients.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: recipe.missingIngredients.take(4).map((ing) {
                    return Chip(
                      label: Text(ing['name'] ?? '', style: const TextStyle(fontSize: 10)),
                      backgroundColor: Colors.red.withOpacity(0.1),
                      visualDensity: VisualDensity.compact,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
