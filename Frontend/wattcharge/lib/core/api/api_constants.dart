import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  ApiConstants._();

  // Platform-aware base URL for local development (10.0.2.2 for Android emulators, localhost for iOS/Web)
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5001/api/v1';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:5001/api/v1';
      }
    } catch (_) {
      // Fallback for non-supported platforms where Platform.isAndroid might throw
    }
    return 'http://localhost:5001/api/v1';
  }

  // Endpoints
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String profile = '/auth/me';
  static const String updateProfile = '/auth/profile';
  static const String logout = '/auth/logout';
  static const String locations = '/locations';
  static const String vehicles = '/vehicles';
}
