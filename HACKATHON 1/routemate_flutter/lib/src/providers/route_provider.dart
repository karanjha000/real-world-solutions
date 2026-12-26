import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:routemate_flutter/src/services/demo_data_generator.dart';

class RouteProvider extends ChangeNotifier {
  // API URL - replace with your Serverpod Cloud URL when deployed
  // ignore: unused_field
  static const _apiBaseUrl = 'http://localhost:8080';
  static const _keyRoutes = 'saved_routes';
  static const _keyMatches = 'saved_matches';
  static const _keyInitialized = 'demo_initialized';

  List<Map<String, dynamic>> _routes = [];
  List<Map<String, dynamic>> _matches = [];
  List<Map<String, dynamic>> _rideRequests = [];
  bool _isLoading = false;
  double _carbonSaved = 0.0;

  List<Map<String, dynamic>> get routes => _routes;
  List<Map<String, dynamic>> get matches => _matches;
  List<Map<String, dynamic>> get rideRequests => _rideRequests;
  bool get isLoading => _isLoading;
  double get carbonSaved => _carbonSaved;

  RouteProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    // If first launch, seed with demo data
    final initialized = prefs.getBool(_keyInitialized) ?? false;
    if (!initialized) {
      _routes = DemoDataGenerator.generateDemoRoutes(1);
      _matches = DemoDataGenerator.generateDemoMatches();
      await _saveToPrefs();
      await prefs.setBool(_keyInitialized, true);
      _calculateCarbonSaved();
      notifyListeners();
      return;
    }

    final routesJson = prefs.getString(_keyRoutes);
    final matchesJson = prefs.getString(_keyMatches);

    if (routesJson != null) {
      _routes = List<Map<String, dynamic>>.from(jsonDecode(routesJson));
    }
    if (matchesJson != null) {
      _matches = List<Map<String, dynamic>>.from(jsonDecode(matchesJson));
    }
    _calculateCarbonSaved();
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRoutes, jsonEncode(_routes));
    await prefs.setString(_keyMatches, jsonEncode(_matches));
  }

  void _calculateCarbonSaved() {
    double total = 0.0;
    final random = Random();

    for (final route in _routes) {
      // Simulate historical rides for demo
      final numRides = random.nextInt(20) + 10; // 10-30 rides per route
      final avgDistance = 12.0; // Average 12km commute
      total += numRides * avgDistance * 0.06; // 60g CO2 saved per km
    }
    _carbonSaved = total;
  }

  /// Load routes from Serverpod backend
  Future<void> loadRoutes() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Real API call (uncomment when backend is deployed):
      // final response = await http.get(Uri.parse('$_apiBaseUrl/routes'));
      // if (response.statusCode == 200) {
      //   _routes = List<Map<String, dynamic>>.from(jsonDecode(response.body));
      // }

      // Demo mode - load from local storage
      await _loadFromPrefs();
    } catch (e) {
      debugPrint('Error loading routes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new route via Serverpod
  Future<bool> addRoute(
    int userId,
    String name,
    double startLat,
    double startLng,
    double endLat,
    double endLng,
    String startAddress,
    String endAddress,
    int departureHour,
    int departureMinute,
    int returnHour,
    int returnMinute,
    List<int> daysOfWeek,
  ) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Real API call:
      // final response = await http.post(
      //   Uri.parse('$_apiBaseUrl/routes'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode({
      //     'user_id': userId,
      //     'name': name,
      //     'start_lat': startLat,
      //     'start_lng': startLng,
      //     'end_lat': endLat,
      //     'end_lng': endLng,
      //     'start_address': startAddress,
      //     'end_address': endAddress,
      //     'departure_time': {'hour': departureHour, 'minute': departureMinute},
      //     'return_time': {'hour': returnHour, 'minute': returnMinute},
      //     'days_of_week': daysOfWeek,
      //   }),
      // );
      // if (response.statusCode == 200 || response.statusCode == 201) {
      //   _routes.add(jsonDecode(response.body));
      //   await _saveToPrefs();
      //   return true;
      // }

      // Demo mode - add to local
      final newRoute = {
        'id': Random().nextInt(10000),
        'user_id': userId,
        'name': name,
        'start_lat': startLat,
        'start_lng': startLng,
        'end_lat': endLat,
        'end_lng': endLng,
        'start_address': startAddress,
        'end_address': endAddress,
        'departure_time': {'hour': departureHour, 'minute': departureMinute},
        'return_time': {'hour': returnHour, 'minute': returnMinute},
        'days_of_week': daysOfWeek,
        'created_at': DateTime.now().toIso8601String(),
        'is_active': true,
      };

      _routes.insert(0, newRoute);
      await _saveToPrefs();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding route: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Delete a route
  Future<bool> deleteRoute(int routeId, int userId) async {
    try {
      // Real API: DELETE $_apiBaseUrl/routes/$routeId
      _routes.removeWhere((r) => r['id'] == routeId);
      await _saveToPrefs();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting route: $e');
      return false;
    }
  }

  /// Load matches from Serverpod backend
  Future<void> loadMatches() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_routes.isEmpty) {
        _matches = DemoDataGenerator.generateDemoMatches();
        await _saveToPrefs();
        _calculateCarbonSaved();
        notifyListeners();
        return;
      } else {
        await _loadFromPrefs();
      }
    } catch (e) {
      debugPrint('Error loading matches: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Find route matches using Serverpod API
  Future<List<Map<String, dynamic>>> findMatches(int routeId) async {
    try {
      // Real API:
      // final response = await http.get(Uri.parse('$_apiBaseUrl/matches?route_id=$routeId'));
      // if (response.statusCode == 200) {
      //   return List<Map<String, dynamic>>.from(jsonDecode(response.body));
      // }
      return _matches;
    } catch (e) {
      debugPrint('Error finding matches: $e');
      return [];
    }
  }

  /// Send a ride request
  Future<bool> sendRideRequest(int requesterId, int routeId, int partnerId, {String? notes}) async {
    try {
      final request = {
        'id': Random().nextInt(10000),
        'requester_id': requesterId,
        'route_id': routeId,
        'partner_id': partnerId,
        'status': 'pending',
        'request_date': DateTime.now().toIso8601String(),
        'notes': notes,
      };
      _rideRequests.add(request);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Accept/reject a ride request
  Future<bool> updateRideRequest(int requestId, int userId, String status) async {
    try {
      final request = _rideRequests.firstWhere((r) => r['id'] == requestId);
      if (request['partner_id'] != userId) return false;
      request['status'] = status;
      if (status == 'accepted') {
        request['accepted_date'] = DateTime.now().toIso8601String();
      }
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
