import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wattcharge/core/api/api_client.dart';
import 'package:wattcharge/core/api/api_constants.dart';
import 'package:wattcharge/core/api/dio_service.dart';
import 'package:wattcharge/features/auth/data/models/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final DioService _dioService;
  static const String _tokenKey = 'auth_token';

  AuthRepository(this._apiClient, this._dioService);

  /// Performs user authentication against endpoint.
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      data: {
        'email': email,
        'password': password,
      },
    );

    // Safely parse JSON string if the network layer returns a raw String
    final responseData = response.data;
    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final payload = dataMap['data'];
    final String token = payload['token'];
    final user = UserModel.fromJson(payload['user']);
    final String message = dataMap['message'] ?? 'User logged in successfully.';

    // Persist token in local storage & update the active Dio interceptor token
    await _saveToken(token);
    _dioService.setToken(token);

    return {
      'user': user,
      'token': token,
      'message': message,
    };
  }

  /// Registers user account.
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      data: {
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'password': password,
        'confirmPassword': confirmPassword,
      },
    );

    // Safely parse JSON string if the network layer returns a raw String
    final responseData = response.data;
    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final payload = dataMap['data'];
    final String token = payload['token'];
    final user = UserModel.fromJson(payload['user']);
    final String message = dataMap['message'] ?? 'User registered successfully.';

    await _saveToken(token);
    _dioService.setToken(token);

    return {
      'user': user,
      'token': token,
      'message': message,
    };
  }

  /// Retains user context from token session verification.
  Future<UserModel?> getProfile() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    _dioService.setToken(token);
    
    final response = await _apiClient.get(ApiConstants.profile);
    final responseData = response.data;
    final Map<String, dynamic> dataMap = responseData is String
        ? jsonDecode(responseData)
        : responseData as Map<String, dynamic>;

    final payload = dataMap['data'];
    return UserModel.fromJson(payload);
  }

  /// Clears user session.
  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConstants.logout);
    } catch (_) {
      // Allow clean logout even if the backend is down
    }
    
    await _clearToken();
    _dioService.clearToken();
  }

  /// Reads stored session token.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
