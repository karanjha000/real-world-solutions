import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/api/dishdecide_service.dart';
import '../core/models/models.dart';

class PantryScreen extends StatefulWidget {
  const PantryScreen({super.key});

  @override
  State<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends State<PantryScreen> {
  final DishDecideService _service = DishDecideService();
  List<PantryItem> _pantryItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPantry();
  }

  Future<void> _loadPantry() async {
    final items = await _service.getPantry();
    setState(() { _pantryItems = items; _isLoading = false; });
  }

  Future<void> _removeItem(int ingredientId) async {
    await _service.removeFromPantry(ingredientId);
    _loadPantry();
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<PantryItem>>{};
    for (final item in _pantryItems) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Pantry', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadPantry),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pantryItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.kitchen_outlined, size: 80, color: AppTheme.textSecondary.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      const Text('Your pantry is empty', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                      const SizedBox(height: 8),
                      const Text('Scan your fridge to add ingredients!', style: TextStyle(color: AppTheme.textSecondary)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: grouped.keys.length,
                  itemBuilder: (context, index) {
                    final category = grouped.keys.elementAt(index);
                    final items = grouped[category]!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          child: Text(category.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary, letterSpacing: 1)),
                        ),
                        ...items.map((item) => Card(
                              margin: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                title: Text(item.ingredientName),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('${item.quantity.toInt()} ${item.unit}', style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                                    IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor, size: 20), onPressed: () => _removeItem(item.ingredientId)),
                                  ],
                                ),
                              ),
                            )),
                      ],
                    );
                  },
                ),
    );
  }
}
