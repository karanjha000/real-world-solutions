import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../core/api/dishdecide_service.dart';
import '../core/models/models.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final DishDecideService _service = DishDecideService();
  AnalyzeImageResult? _analysisResult;
  bool _isAnalyzing = false;
  String? _errorMessage;

  Future<void> _pickAndAnalyze(ImageSource source) async {
    setState(() { _isAnalyzing = true; _errorMessage = null; _analysisResult = null; });

    final result = source == ImageSource.camera
        ? await _service.analyzeImageFromCamera()
        : await _service.analyzeImageFromGallery();

    setState(() {
      _analysisResult = result;
      _isAnalyzing = false;
      if (!result.success) _errorMessage = result.errorMessage ?? 'Analysis failed';
    });

    // If ingredients found, navigate to recipe results
    if (result.success && result.ingredients.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 500), () {
        _showRecipeResults(result.ingredients);
      });
    }
  }

  Future<void> _showRecipeResults(List<DetectedIngredient> ingredients) async {
    final ingredientIds = ingredients.map((i) => i.ingredientId).toList();
    final recipes = await _service.getRecipesByIngredients(ingredientIds);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeResultsScreen(ingredients: ingredients, recipes: recipes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Ingredients', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.camera_alt, size: 100, color: AppTheme.primaryColor),
            const SizedBox(height: 24),
            const Text(
              'Snap a photo of your fridge or pantry',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 12),
            const Text(
              'DishDecide will analyze the colors in your photo to detect ingredients and suggest recipes you can make.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 32),
            if (_isAnalyzing)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Analyzing your ingredients...', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text('This may take a moment', style: TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                ],
              )
            else if (_errorMessage != null)
              Column(
                children: [
                  Icon(Icons.error_outline, size: 48, color: AppTheme.errorColor),
                  const SizedBox(height: 12),
                  Text(_errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.errorColor)),
                  const SizedBox(height: 16),
                ],
              )
            else if (_analysisResult != null && _analysisResult!.ingredients.isNotEmpty)
              Column(
                children: [
                  Icon(Icons.check_circle, size: 48, color: AppTheme.successColor),
                  const SizedBox(height: 12),
                  Text('Detected ${_analysisResult!.ingredients.length} ingredients!', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.successColor)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _analysisResult!.ingredients.map((ing) {
                      return Chip(
                        label: Text('${ing.name} (${(ing.confidence * 100).toInt()}%)'),
                        backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(_analysisResult!.analysisSummary, style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary)),
                ],
              ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isAnalyzing ? null : () => _pickAndAnalyze(ImageSource.camera),
              icon: const Icon(Icons.camera_alt, size: 28),
              label: const Text('Take Photo', style: TextStyle(fontSize: 18)),
              style: ElevatedButton(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ).copyWith(elevation: MaterialStateProperty.all(4)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _isAnalyzing ? null : () => _pickAndAnalyze(ImageSource.gallery),
              icon: const Icon(Icons.photo_library),
              label: const Text('Choose from Gallery', style: TextStyle(fontSize: 16)),
              style: OutlinedButton(
                foregroundColor: AppTheme.primaryColor,
                side: const BorderSide(color: AppTheme.primaryColor),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ).copyWith(),
            ),
          ],
        ),
      ),
    );
  }
}
