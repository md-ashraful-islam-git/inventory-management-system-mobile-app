import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/api_service.dart';
import '../models/api_response.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/auth/login', data: {
        'email': email,
        'password': password,
      });

      final apiResponse = ApiResponse.fromJson(response.data);

      if (apiResponse.success && apiResponse.token != null) {
        await _storage.write(key: 'token', value: apiResponse.token);
        if (apiResponse.user != null) {
          _user = apiResponse.user;
          // Persist user role/info if needed
          await _storage.write(key: 'user_role', value: _user!.role?.toString().split('.').last);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = apiResponse.message ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = _apiService.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String phoneNumber) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.post('/api/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'phoneNumber': phoneNumber,
        'role': 'ADMIN',
      });

      final apiResponse = ApiResponse.fromJson(response.data);

      if (apiResponse.success) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = apiResponse.message ?? 'Registration failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = _apiService.getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.deleteAll();
    _user = null;
    notifyListeners();
  }

  Future<void> checkSession() async {
    final token = await _storage.read(key: 'token');
    if (token != null) {
      try {

        final response = await _apiService.get('/api/users/current');
        final apiResponse = ApiResponse.fromJson(response.data);
        if (apiResponse.success) {
          _user = apiResponse.user;
          notifyListeners();
        }
      } catch (e) {

        await logout();
      }
    }
  }
}
