import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/models/models.dart';

class RecipeResultsScreen extends StatelessWidget {
  final List<DetectedIngredient> ingredients;
  final List<RecipeMatchResult> recipes;

  const RecipeResultsScreen({super.key, required this.ingredients, required this.recipes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes You Can Make', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Column(
        children: [
          // Detected ingredients banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: AppTheme.primaryColor.withOpacity(0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Detected Ingredients', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: ingredients.map((ing) {
                    return Chip(
                      label: Text(ing.name),
                      avatar: CircleAvatar(backgroundColor: _getColorForConfidence(ing.confidence), radius: 10, child: Text('${(ing.confidence * 100).toInt()}', style: const TextStyle(fontSize: 9, color: Colors.white))),
                      backgroundColor: AppTheme.secondaryColor.withOpacity(0.15),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: recipes.isEmpty
                ? const Center(child: Text('No matching recipes found.\nTry scanning more ingredients!', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: AppTheme.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      final matchColor = recipe.matchPercentage >= 70 ? AppTheme.successColor : recipe.matchPercentage >= 40 ? AppTheme.accentColor : AppTheme.textSecondary;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () => Navigator.pushNamed(context, '/recipeDetail', arguments: recipe.recipeId),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(recipe.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(color: matchColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: matchColor)),
                                      child: Text('${recipe.matchPercentage.toStringAsFixed(0)}% match', style: TextStyle(color: matchColor, fontWeight: FontWeight.bold, fontSize: 12)),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(recipe.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.textSecondary)),
                                const SizedBox(height: 8),
                                LinearProgressIndicator(value: recipe.matchPercentage / 100, minHeight: 6, backgroundColor: Colors.grey[200], valueColor: AlwaysStoppedAnimation<Color>(matchColor)),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Chip(label: Text(recipe.difficulty, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                                    const SizedBox(width: 8),
                                    Text('${recipe.totalTimeMinutes} min', style: const TextStyle(fontSize: 12)),
                                    const Spacer(),
                                    Text('${recipe.caloriesPerServing ?? 0} cal', style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _getColorForConfidence(double confidence) {
    if (confidence > 0.7) return AppTheme.successColor;
    if (confidence > 0.4) return AppTheme.accentColor;
    return AppTheme.textSecondary;
  }
}
