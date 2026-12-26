import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mindlog_app/main.dart' as app;
import 'package:mindlog_app/features/mood/mood_screen.dart';
import 'package:mindlog_app/features/analytics/analytics_screen.dart';

void main() {
  group('MindLog App', () {
    testWidgets('app launches and shows MindLog branding', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: app.MindLogApp()),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('MindLog'), findsOneWidget);
      expect(find.text('Your thoughts, patterns & growth.'), findsOneWidget);
    });

    testWidgets('shows sign-in form fields', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: app.MindLogApp()),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Create an account'), findsOneWidget);
    });

    testWidgets('sign-in navigates to journal', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(child: app.MindLogApp()),
      );
      await tester.pump(const Duration(milliseconds: 100));
      final emailField = find.byType(TextField).first;
      await tester.enterText(emailField, 'test@mindlog.app');
      await tester.tap(find.text('Sign In'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('My Journal'), findsOneWidget);
    });

    testWidgets('mood screen has tracker UI', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: const MoodScreen()),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Mood Tracker'), findsOneWidget);
      expect(find.text('Log a mood'), findsOneWidget);
    });

    testWidgets('analytics screen shows insights', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: const AnalyticsScreen()),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Insights'), findsOneWidget);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('Improving Trend'), findsOneWidget);
    });
  });
}
