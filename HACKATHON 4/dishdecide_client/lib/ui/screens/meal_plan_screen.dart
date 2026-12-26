import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/api/dishdecide_service.dart';
import '../core/models/models.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  final DishDecideService _service = DishDecideService();
  DateTime _weekStart = _getWeekStart(DateTime.now());
  MealPlanWeekResult? _mealPlan;
  bool _isLoading = true;

  static DateTime _getWeekStart(DateTime date) {
    final d = date.subtract(Duration(days: date.weekday % 7));
    return DateTime(d.year, d.month, d.day);
  }

  @override
  void initState() {
    super.initState();
    _loadMealPlan();
  }

  Future<void> _loadMealPlan() async {
    final plan = await _service.getMealPlan(_weekStart);
    setState(() { _mealPlan = plan; _isLoading = false; });
  }

  void _changeWeek(int delta) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: delta * 7));
      _isLoading = true;
    });
    _loadMealPlan();
  }

  Future<void> _generateGroceryList() async {
    final groceryList = await _service.generateGroceryList(_weekStart);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Grocery List'),
        content: SizedBox(
          width: double.maxFinite,
          child: groceryList.items.isEmpty
              ? const Text('No items needed.')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: groceryList.items.length,
                  itemBuilder: (context, index) {
                    final item = groceryList.items[index];
                    return CheckboxListTile(
                      value: item.checked,
                      title: Text('${item.amount} ${item.name}'),
                      onChanged: (value) {},
                    );
                  },
                ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final meals = ['Breakfast', 'Lunch', 'Dinner', 'Snack'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Plan', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: _generateGroceryList,
            tooltip: 'Generate Grocery List',
          ),
        ],
      ),
      body: Column(
        children: [
          // Week navigation
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(onPressed: () => _changeWeek(-1), icon: const Icon(Icons.chevron_left)),
                Text('Week of ${_weekStart.day}/${_weekStart.month}/${_weekStart.year}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                IconButton(onPressed: () => _changeWeek(1), icon: const Icon(Icons.chevron_right)),
              ],
            ),
          ),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_mealPlan == null || _mealPlan!.meals.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.calendar_month_outlined, size: 80, color: AppTheme.textSecondary.withOpacity(0.4)),
                    const SizedBox(height: 16),
                    const Text('No meals planned this week', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: days.length,
                itemBuilder: (context, dayIndex) {
                  final dayMeals = _mealPlan!.meals.where((m) => m.dayOfWeek == dayIndex).toList();
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ExpansionTile(
                      title: Text(days[dayIndex], style: const TextStyle(fontWeight: FontWeight.bold)),
                      children: meals.map((mealType) {
                        final planEntry = dayMeals.firstWhere((m) => m.mealType == mealType, orElse: () => MealPlanEntry(weekStartDate: _weekStart, dayOfWeek: dayIndex, mealType: mealType));
                        return ListTile(
                          title: Text(mealType, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                          trailing: planEntry.recipeId != null
                              ? Chip(label: Text(planEntry.recipeName ?? 'Meal'), backgroundColor: AppTheme.secondaryColor.withOpacity(0.15))
                              : const Chip(label: Text('Empty'), backgroundColor: Colors.grey),
                        );
                      }).toList(),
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
