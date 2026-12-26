import 'package:flutter/material.dart';
import 'ui/themes/app_theme.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/camera_screen.dart';
import 'ui/screens/pantry_screen.dart';
import 'ui/screens/meal_plan_screen.dart';
import 'ui/screens/recipe_detail_screen.dart';
import 'ui/screens/search_screen.dart';

void main() {
  runApp(const DishDecideApp());
}

class DishDecideApp extends StatelessWidget {
  const DishDecideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DishDecide',
      theme: AppTheme.lightTheme,
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/camera': (context) => const CameraScreen(),
        '/recipeDetail': (context) => RecipeDetailScreen(recipeId: ModalRoute.of(context)!.settings.arguments as int),
        '/search': (context) => const SearchScreen(),
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const CameraScreen(),
    const PantryScreen(),
    const MealPlanScreen(),
    const SearchScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.camera_alt), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.kitchen), label: 'Pantry'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'Meal Plan'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
        ],
      ),
    );
  }
}
