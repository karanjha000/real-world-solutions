import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/soundscape.dart';
import '../models/app_user.dart';

class ApiService {
  static const String baseUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

  static Future<List<Soundscape>> getSoundscapes() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((s) => Soundscape.fromJson(s)).toList();
      }
    } catch (e) {
      debugPrint('API error: $e');
    }
    return [];
  }

  static Future<Soundscape?> createSoundscape(Soundscape soundscape) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/soundscapes/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(soundscape.toJson()),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return Soundscape.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      debugPrint('Create error: $e');
    }
    return null;
  }

  static Future<void> upvote(int soundscapeId) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/api/soundscapes/$soundscapeId/upvote'),
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Upvote error: $e');
    }
  }

  static Future<Map<String, int>> getLabelDistribution() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/analytics/labels'),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return Map<String, int>.from(jsonDecode(response.body));
      }
    } catch (e) {
      debugPrint('Stats error: $e');
    }
    return {};
  }

  static Future<AppUser?> getOrCreateUser(String email, String name) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/users/getOrCreate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'displayName': name}),
      ).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return AppUser.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      debugPrint('User error: $e');
    }
    return null;
  }
}
