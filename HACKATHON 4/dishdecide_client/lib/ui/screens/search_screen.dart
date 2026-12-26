import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/api/dishdecide_service.dart';
import '../core/models/models.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final DishDecideService _service = DishDecideService();
  final TextEditingController _controller = TextEditingController();
  List<SimpleRecipe> _results = [];
  bool _isLoading = false;

  Future<void> _search(String query) async {
    if (query.isEmpty) { setState(() => _results = []); return; }
    setState(() => _isLoading = true);
    final recipes = await _service.searchRecipes(query);
    setState(() { _results = recipes; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Search by name, cuisine, or tag...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear), onPressed: () { _controller.clear(); _search(''); }) : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                    ? Center(child: Text(_controller.text.isEmpty ? 'Search for recipes' : 'No recipes found', style: const TextStyle(color: AppTheme.textSecondary)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final recipe = _results[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(recipe.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(recipe.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: Chip(label: Text(recipe.difficulty, style: const TextStyle(fontSize: 11)), visualDensity: VisualDensity.compact),
                              onTap: () => Navigator.pushNamed(context, '/recipeDetail', arguments: recipe.id),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
