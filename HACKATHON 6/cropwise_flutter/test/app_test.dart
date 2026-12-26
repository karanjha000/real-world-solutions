import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cropwise_flutter/main.dart';

void main() {
  group('CropWiseApp', () {
    testWidgets('App launches on Crops tab', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      expect(find.text('Crop Encyclopedia'), findsOneWidget);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testWidgets('Advisory screen has all input fields', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      await tester.tap(find.text('Advisory'));
      await tester.pumpAndSettle();
      expect(find.text('Season (Rabi / Kharif)'), findsOneWidget);
      expect(find.text('Available Water (mm)'), findsOneWidget);
      expect(find.text('Min Temp (°C)'), findsOneWidget);
      expect(find.text('Max Temp (°C)'), findsOneWidget);
      expect(find.text('Get Recommendations'), findsOneWidget);
    });

    testWidgets('About screen shows version', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(find.text('Version'), findsOneWidget);
    });

    testWidgets('Search screen empty state', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Start typing to search'), findsOneWidget);
    });

    testWidgets('Community screen loads', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      await tester.tap(find.text('Community'));
      await tester.pumpAndSettle();
      expect(find.text('Farmer Community'), findsOneWidget);
    });

    testWidgets('Market screen loads', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      await tester.tap(find.text('Market'));
      await tester.pumpAndSettle();
      expect(find.text('Market Prices'), findsOneWidget);
    });

    testWidgets('All 5 tabs navigate correctly', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      for (final label in ['Market', 'Advisory', 'Search', 'Community', 'About']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('Advisory has default values', (tester) async {
      await tester.pumpWidget(const CropWiseApp());
      await tester.tap(find.text('Advisory'));
      await tester.pumpAndSettle();
      expect(find.text('Rabi'), findsOneWidget);
      expect(find.text('500'), findsOneWidget);
    });
  });
}
