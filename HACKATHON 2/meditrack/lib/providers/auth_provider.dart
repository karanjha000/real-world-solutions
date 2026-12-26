import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isAuthenticated = false;
  bool _isLoading = false;
  int? _userId;
  String? _userName;
  String? _userEmail;
  String? _authToken;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  int? get userId => _userId;
  String? get userName => _userName;
  String? get userEmail => _userEmail;

  AuthProvider() {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    _userId = prefs.getInt('user_id');
    _userName = prefs.getString('user_name');
    _userEmail = prefs.getString('user_email');
    _isAuthenticated = _authToken != null && _userId != null;
    notifyListeners();
  }

  Future<void> register(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/v1/auth/register', {
        'email': email,
        'password': password,
        'name': name,
      });

      _userId = response['id'] as int?;
      _userName = name;
      _userEmail = email;

      final prefs = await SharedPreferences.getInstance();
      if (_userId != null) await prefs.setInt('user_id', _userId!);
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);

      _isAuthenticated = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/v1/auth/login', {
        'email': email,
        'password': password,
      });

      _authToken = response['token'] as String?;
      _userId = response['userId'] as int?;

      final prefs = await SharedPreferences.getInstance();
      if (_authToken != null) await prefs.setString('auth_token', _authToken!);
      if (_userId != null) await prefs.setInt('user_id', _userId!);

      try {
        final profile = await _apiService.get('/api/v1/auth/profile?userId=$_userId');
        _userName = profile['name'] as String?;
        _userEmail = profile['email'] as String?;
        await prefs.setString('user_name', _userName ?? '');
        await prefs.setString('user_email', _userEmail ?? '');
      } catch (e) {
        _userName = email.split('@')[0];
        _userEmail = email;
      }

      _isAuthenticated = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _userId = null;
    _userName = null;
    _userEmail = null;
    _authToken = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
