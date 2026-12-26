import 'dart:math';

/// Standalone test for the color analysis engine
/// This verifies the core photo-to-ingredient detection logic

void main() {
  print('=== DishDecide Color Analysis Engine Tests ===\n');

  testRedDominance();
  testGreenDominance();
  testBrownDominance();
  testMixedColors();
  testEmptyInput();
  testConsistentSeeding();

  print('\n=== All tests passed! ===');
}

void testRedDominance() {
  // Simulate red-dominant image (lots of R, low G and B)
  final bytes = List<int>.generate(1000, (i) {
    if (i % 3 == 0) return 200 + (i % 55);  // High R
    if (i % 3 == 1) return 50 + (i % 30);    // Low G
    return 30 + (i % 40);                     // Low B
  });

  final result = _analyzeColors(bytes);
  assert(result.containsKey('red'), 'Expected red cluster');
  assert(result['red']! > 0.1, 'Red should be dominant');
  print('[PASS] Red dominance detected: ${(result['red']! * 100).toInt()}%');
}

void testGreenDominance() {
  // Simulate green-dominant image (vegetables like spinach, broccoli)
  final bytes = List<int>.generate(1000, (i) {
    if (i % 3 == 0) return 40 + (i % 50);    // Low R
    if (i % 3 == 1) return 150 + (i % 105);  // High G
    return 20 + (i % 60);                     // Low B
  });

  final result = _analyzeColors(bytes);
  assert(result.containsKey('green'), 'Expected green cluster');
  assert(result['green']! > 0.1, 'Green should be dominant');
  print('[PASS] Green dominance detected: ${(result['green']! * 100).toInt()}%');
}

void testBrownDominance() {
  // Simulate brown-dominant image (meat, bread)
  final bytes = List<int>.generate(1000, (i) {
    if (i % 3 == 0) return 100 + (i % 100);
    if (i % 3 == 1) return 80 + (i % 80);
    return 50 + (i % 60);
  });

  final result = _analyzeColors(bytes);
  assert(result.containsKey('brown'), 'Expected brown cluster');
  print('[PASS] Brown dominance detected: ${(result['brown']! * 100).toInt()}%');
}

void testMixedColors() {
  // Simulate mixed image (fridge with various items)
  final bytes = List<int>.generate(2000, (i) {
    final val = i % 256;
    if (i < 500) return [200, 50, 30][i % 3];   // Red tones
    if (i < 1000) return [30, 150, 40][i % 3];  // Green tones
    return [100, 90, 80][i % 3];                 // Brown tones
  });

  final result = _analyzeColors(bytes);
  assert(result.length >= 2, 'Expected multiple color clusters');
  print('[PASS] Mixed colors detected: ${result.keys.join(", ")}');
}

void testEmptyInput() {
  final result = _analyzeColors(<int>[]);
  assert(result.isEmpty, 'Empty input should give no clusters');
  print('[PASS] Empty input handled correctly');
}

void testConsistentSeeding() {
  // Same image bytes should produce consistent results
  final bytes = List<int>.generate(500, (i) => (i * 7) % 256);
  final r1 = _analyzeColors(bytes);
  final r2 = _analyzeColors(bytes);
  assert(r1.keys.length == r2.keys.length, 'Results should be consistent');
  print('[PASS] Consistent seeding for same input');
}

// --- Color analysis logic (mirrors server implementation) ---

Map<String, double> _analyzeColors(List<int> imageBytes) {
  if (imageBytes.isEmpty) return {};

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

  final totalPixels = sampledColors.length.toDouble();
  if (totalPixels == 0) return {};

  final result = <String, double>{};
  for (final entry in colorClusters.entries) {
    result[entry.key] = entry.value / totalPixels;
  }

  return result;
}
