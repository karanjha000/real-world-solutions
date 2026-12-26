import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const _keyIsLoggedIn = 'isLoggedIn';
  static const _keyIsOnboarded = 'isOnboarded';
  static const _keyCurrentUser = 'currentUser';

  bool _isLoggedIn = false;
  bool _isOnboarded = false;
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;

  bool get isLoggedIn => _isLoggedIn;
  bool get isOnboarded => _isOnboarded;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    _isOnboarded = prefs.getBool(_keyIsOnboarded) ?? false;
    final userJson = prefs.getString(_keyCurrentUser);
    if (userJson != null) {
      _currentUser = jsonDecode(userJson);
    }
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    await _loadFromPrefs();
  }

  Future<void> completeOnboarding() async {
    _isOnboarded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsOnboarded, true);
    notifyListeners();
  }

  Future<bool> register(String name, String email, String password, {String? phone}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Replace with actual API call to Serverpod
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 1000));

      final user = <String, dynamic>{
        'id': 1,
        'name': name,
        'email': email,
        'phone': phone,
      };

      _currentUser = user;
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyCurrentUser, jsonEncode(user));

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Replace with actual API call to Serverpod
      await Future.delayed(const Duration(milliseconds: 800));

      final user = <String, dynamic>{
        'id': 1,
        'name': email.split('@')[0],
        'email': email,
      };

      _currentUser = user;
      _isLoggedIn = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsLoggedIn, true);
      await prefs.setString(_keyCurrentUser, jsonEncode(user));

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _currentUser = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
    await prefs.remove(_keyCurrentUser);

    notifyListeners();
  }
}
