import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../services/api_service.dart';

class MedicationProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> _medications = [];
  List<Map<String, dynamic>> get medications => _medications;

  List<Map<String, dynamic>> _todayMedications = [];
  List<Map<String, dynamic>> get todayMedications => _todayMedications;

  int get totalToday => _todayMedications.length;
  int get takenToday => _todayMedications.where((m) => m['taken'] == true).length;
  int get todayAdherence => totalToday > 0 ? ((takenToday / totalToday) * 100).round() : 0;

  List<Map<String, dynamic>> _adherenceTrend = [];
  List<Map<String, dynamic>> get adherenceTrend => _adherenceTrend;

  int _adherenceRate = 0;
  int get adherenceRate => _adherenceRate;

  int _streakDays = 0;
  int get streakDays => _streakDays;

  List<String> _aiSuggestions = [];
  List<String> get aiSuggestions => _aiSuggestions;

  List<String> _aiWarnings = [];
  List<String> get aiWarnings => _aiWarnings;

  Future<void> loadMedications(int userId) async {
    try {
      final result = await _apiService.get('/api/v1/medications/user/$userId');
      _medications = List<Map<String, dynamic>>.from(result);
      _updateTodayMedications();
      notifyListeners();
    } catch (e) {
      print('Error loading medications: $e');
    }
  }

  Future<void> loadTodayMedications() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayString = today.toIso8601String();

    final todayIntakes = _medications.map((med) {
      final hasIntake = med['hasIntakeToday'] ?? false;
      return Map<String, dynamic>.from(med);
    }).toList();

    _todayMedications = todayIntakes;
    notifyListeners();
  }

  Future<void> addMedication({
    required int userId,
    required String name,
    required String genericName,
    required double dosage,
    required String unit,
    required String form,
    required String frequency,
    String? instructions,
  }) async {
    try {
      final result = await _apiService.post('/api/v1/medications/add', {
        'userId': userId,
        'name': name,
        'genericName': genericName,
        'dosage': dosage,
        'unit': unit,
        'form': form,
        'frequency': frequency,
        'instructions': instructions,
        'startDate': DateTime.now().toIso8601String(),
        'colorCode': _getColorForMedication(name),
      });

      _medications.insert(0, Map<String, dynamic>.from(result));
      _updateTodayMedications();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteMedication(dynamic medicationId) async {
    try {
      final id = medicationId is int ? medicationId : int.tryParse(medicationId.toString()) ?? 0;
      await _apiService.post('/api/v1/medications/delete', {'id': id});
      _medications.removeWhere((m) => m['id'] == id);
      _updateTodayMedications();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAsTaken(dynamic medicationId) async {
    try {
      final id = medicationId is int ? medicationId : int.tryParse(medicationId.toString()) ?? 0;
      final now = DateTime.now();
      await _apiService.post('/api/v1/adherence/record', {
        'medicationId': id,
        'scheduledTime': DateTime(now.year, now.month, now.day, now.hour).toIso8601String(),
        'actualTime': now.toIso8601String(),
        'status': 'taken',
      });

      final index = _medications.indexWhere((m) => m['id'] == id);
      if (index != -1) {
        _medications[index] = Map<String, dynamic>.from(_medications[index]);
        _medications[index]['taken'] = true;
      }
      _updateTodayMedications();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> loadAnalytics(int userId, int days) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));

      final report = await _apiService.get(
        '/api/v1/adherence/report?userId=$userId&startDate=${startDate.toIso8601String()}&endDate=${DateTime.now().toIso8601String()}',
      );

      _adherenceRate = report['adherenceRate'] ?? 0;
      _streakDays = _calculateStreak(report);
      _adherenceTrend = await _apiService.get(
        '/api/v1/analytics/trend?userId=$userId&days=$days',
      );

      try {
        final suggestionsResult = await _apiService.post('/api/v1/ai/suggest', {
          'userId': userId,
          'periodStart': startDate.toIso8601String(),
          'periodEnd': DateTime.now().toIso8601String(),
        });
        _aiSuggestions = List<String>.from(suggestionsResult['suggestions'] ?? []);
        _aiWarnings = List<String>.from(suggestionsResult['warnings'] ?? []);
      } catch (e) {
        _aiSuggestions = [];
        _aiWarnings = [];
      }

      notifyListeners();
    } catch (e) {
      print('Error loading analytics: $e');
    }
  }

  Future<Map<String, int>> getHealthInsights(int userId) async {
    try {
      final result = await _apiService.get('/api/v1/analytics/insights?userId=$userId');
      return Map<String, int>.from(result);
    } catch (e) {
      return {};
    }
  }

  void _updateTodayMedications() {
    _todayMedications = _medications.map((med) {
      return Map<String, dynamic>.from(med);
    }).toList();
  }

  int _calculateStreak(Map<String, dynamic> report) {
    try {
      final dailyTrends = report['dailyTrends'] as List?;
      if (dailyTrends == null || dailyTrends.isEmpty) return 0;

      int streak = 0;
      for (final day in dailyTrends.reversed) {
        final taken = day['taken'] ?? 0;
        final total = day['total'] ?? 0;
        if (total > 0 && taken == total) {
          streak++;
        } else {
          break;
        }
      }
      return streak;
    } catch (e) {
      return 0;
    }
  }

  String _getColorForMedication(String name) {
    final colors = ['#4F46E5', '#7C3AED', '#EC4899', '#F59E0B', '#10B981', '#3B82F6', '#EF4444'];
    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash += name.codeUnitAt(i);
    }
    return colors[hash % colors.length];
  }
}
