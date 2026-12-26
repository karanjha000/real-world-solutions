import 'package:flutter_test/flutter_test.dart';
import 'package:meditrack_flutter/providers/auth_provider.dart';
import 'package:meditrack_flutter/providers/medication_provider.dart';
import 'package:meditrack_flutter/services/api_service.dart';

void main() {
  group('AuthProvider Tests', () {
    test('AuthProvider initializes with unauthenticated state', () {
      final provider = AuthProvider();
      expect(provider.isAuthenticated, false);
      expect(provider.userId, isNull);
      expect(provider.userName, isNull);
    });

    test('ApiService mock returns data', () async {
      final api = ApiService();
      final result = await api.get('/test');
      expect(result, isA<Map>());
    });

    test('ApiService mock post returns token on login', () async {
      final api = ApiService();
      final result = await api.post('/api/v1/auth/login', {
        'email': 'test@example.com',
        'password': 'testpass',
      });
      expect(result['token'], isNotNull);
      expect(result['userId'], equals(1));
    });

    test('ApiService mock post returns id on register', () async {
      final api = ApiService();
      final result = await api.post('/api/v1/auth/register', {
        'email': 'new@example.com',
        'password': 'testpass',
        'name': 'Test User',
      });
      expect(result['id'], isNotNull);
      expect(result['email'], equals('new@example.com'));
    });

    test('ApiService mock scan returns medications', () async {
      final api = ApiService();
      final result = await api.post('/api/v1/ai/scan', {
        'userId': 1,
        'rawText': 'Take Metformin 500mg once daily',
      });
      final meds = result['medications'] as List;
      expect(meds.isNotEmpty, true);
      expect(meds[0]['name'], equals('Metformin'));
    });

    test('ApiService mock scan detects multiple drugs', () async {
      final api = ApiService();
      final result = await api.post('/api/v1/ai/scan', {
        'userId': 1,
        'rawText': 'Take Aspirin 81mg and Warfarin 5mg once daily',
      });
      final meds = result['medications'] as List;
      expect(meds.length, greaterThanOrEqualTo(2));
    });
  });

  group('MedicationProvider Tests', () {
    test('MedicationProvider initializes with empty lists', () {
      final provider = MedicationProvider();
      expect(provider.medications, isEmpty);
      expect(provider.todayMedications, isEmpty);
      expect(provider.totalToday, 0);
      expect(provider.takenToday, 0);
      expect(provider.todayAdherence, 0);
    });

    test('MedicationProvider adherence is 0 with no medications', () {
      final provider = MedicationProvider();
      expect(provider.adherenceRate, equals(0));
      expect(provider.streakDays, equals(0));
    });
  });

  group('Integration Tests', () {
    test('Full user flow: register -> login -> add medication -> scan -> analytics', () async {
      final api = ApiService();

      // Register
      final registerResult = await api.post('/api/v1/auth/register', {
        'email': 'test@meditrack.com',
        'password': 'securepass',
        'name': 'Test User',
      });
      expect(registerResult['id'], isNotNull);

      // Login
      final loginResult = await api.post('/api/v1/auth/login', {
        'email': 'test@meditrack.com',
        'password': 'securepass',
      });
      expect(loginResult['token'], isNotNull);
      expect(loginResult['userId'], equals(registerResult['id']));

      // Add medication
      final medResult = await api.post('/api/v1/medications/add', {
        'userId': registerResult['id'],
        'name': 'TestMed',
        'genericName': 'testgeneric',
        'dosage': 100,
        'unit': 'mg',
        'form': 'tablet',
        'frequency': 'once_daily',
      });
      expect(medResult['id'], isNotNull);

      // Scan prescription
      final scanResult = await api.post('/api/v1/ai/scan', {
        'userId': registerResult['id'],
        'rawText': 'Prescription: Aspirin 81mg once daily',
      });
      expect(scanResult['confidence'], greaterThan(0));
      expect(scanResult['medications'], isA<List>());

      // Record intake
      final intakeResult = await api.post('/api/v1/adherence/record', {
        'medicationId': medResult['id'],
        'scheduledTime': DateTime.now().toIso8601String(),
        'actualTime': DateTime.now().toIso8601String(),
        'status': 'taken',
      });
      expect(intakeResult['success'], true);

      // Get adherence report
      final report = await api.get('/api/v1/adherence/report?userId=${registerResult['id']}&startDate=${DateTime.now().toIso8601String()}&endDate=${DateTime.now().toIso8601String()}');
      expect(report['adherenceRate'], isA<int>());

      // Get analytics
      final analytics = await api.get('/api/v1/analytics/insights?userId=${registerResult['id']}');
      expect(analytics['activeMedications'], isA<int>());
    });
  });
}
