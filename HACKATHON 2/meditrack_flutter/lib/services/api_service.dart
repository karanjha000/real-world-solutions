import 'package:flutter/foundation.dart';

class ApiService {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  Future<dynamic> get(String endpoint) async {
    try {
      if (kDebugMode) {
        print('API GET: $_baseUrl$endpoint');
      }
      return _mockGet(endpoint);
    } catch (e) {
      throw Exception('GET request failed: $e');
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      if (kDebugMode) {
        print('API POST: $_baseUrl$endpoint');
      }
      return _mockPost(endpoint, body);
    } catch (e) {
      throw Exception('POST request failed: $e');
    }
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      if (kDebugMode) {
        print('API PUT: $_baseUrl$endpoint');
      }
      return _mockPut(endpoint, body);
    } catch (e) {
      throw Exception('PUT request failed: $e');
    }
  }

  dynamic _mockGet(String endpoint) {
    if (endpoint.contains('/auth/profile')) {
      return {'id': 1, 'name': 'User', 'email': 'user@example.com'};
    }
    if (endpoint.contains('/medications/user/')) {
      return [];
    }
    if (endpoint.contains('/adherence/report')) {
      return {
        'userId': 1,
        'totalDoses': 10,
        'takenDoses': 7,
        'missedDoses': 2,
        'skippedDoses': 1,
        'adherenceRate': 70,
        'dailyTrends': [],
        'generatedAt': DateTime.now().toIso8601String(),
      };
    }
    if (endpoint.contains('/analytics/insights')) {
      return {
        'missedLast30Days': 3,
        'activeMedications': 2,
        'uniqueMedicationsTaken': 2,
      };
    }
    if (endpoint.contains('/analytics/trend')) {
      return [];
    }
    return {};
  }

  dynamic _mockPost(String endpoint, Map<String, dynamic> body) {
    if (endpoint.contains('/auth/register')) {
      return {'id': 1, 'email': body['email'], 'name': body['name']};
    }
    if (endpoint.contains('/auth/login')) {
      return {
        'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'userId': 1,
        'expiresAt': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
      };
    }
    if (endpoint.contains('/medications/add')) {
      return {
        'id': DateTime.now().millisecondsSinceEpoch,
        ...body,
      };
    }
    if (endpoint.contains('/medications/delete')) {
      return {'success': true};
    }
    if (endpoint.contains('/adherence/record')) {
      return {'success': true};
    }
    if (endpoint.contains('/ai/scan')) {
      return {
        'prescriptionId': DateTime.now().millisecondsSinceEpoch,
        'medications': _mockScanMedications(body['rawText'] ?? ''),
        'confidence': 0.88,
        'rawText': body['rawText'] ?? '',
        'interactions': [],
        'warnings': [],
        'message': 'Prescription processed successfully',
      };
    }
    if (endpoint.contains('/ai/suggest')) {
      return {
        'suggestions': ['Consider setting reminders at multiple times throughout the day.'],
        'warnings': [],
        'adherenceRate': 0.75,
        'bestReminderTime': 'morning (8:00 AM)',
      };
    }
    return {'success': true};
  }

  dynamic _mockPut(String endpoint, Map<String, dynamic> body) {
    return {'success': true};
  }

  List<Map<String, dynamic>> _mockScanMedications(String text) {
    final textLower = text.toLowerCase();
    final knownDrugs = [
      {'name': 'Metformin', 'generic': 'metformin', 'dose': 500, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Lisinopril', 'generic': 'lisinopril', 'dose': 10, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Aspirin', 'generic': 'acetylsalicylic acid', 'dose': 81, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Atorvastatin', 'generic': 'atorvastatin', 'dose': 20, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Omeprazole', 'generic': 'omeprazole', 'dose': 20, 'unit': 'mg', 'form': 'capsule'},
      {'name': 'Amoxicillin', 'generic': 'amoxicillin', 'dose': 500, 'unit': 'mg', 'form': 'capsule'},
      {'name': 'Ibuprofen', 'generic': 'ibuprofen', 'dose': 400, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Warfarin', 'generic': 'warfarin', 'dose': 5, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Metoprolol', 'generic': 'metoprolol', 'dose': 25, 'unit': 'mg', 'form': 'tablet'},
      {'name': 'Gabapentin', 'generic': 'gabapentin', 'dose': 300, 'unit': 'mg', 'form': 'capsule'},
      {'name': 'Levothyroxine', 'generic': 'levothyroxine', 'dose': 50, 'unit': 'mcg', 'form': 'tablet'},
      {'name': 'Amlodipine', 'generic': 'amlodipine', 'dose': 5, 'unit': 'mg', 'form': 'tablet'},
    ];

    final found = <Map<String, dynamic>>[];
    for (final drug in knownDrugs) {
      if (textLower.contains((drug['name'] as String).toLowerCase())) {
        found.add({
          'name': drug['name'] as String,
          'genericName': drug['generic'] as String,
          'dosage': drug['dose'] as int,
          'unit': drug['unit'] as String,
          'form': drug['form'] as String,
          'frequency': 'once_daily',
          'confidence': 0.88,
        });
      }
    }
    return found;
  }
}
