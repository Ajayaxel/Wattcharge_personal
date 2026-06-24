import 'package:dio/dio.dart';

class ApiInterceptor extends Interceptor {
  String? _token;

  /// Updates the active authentication token.
  void setToken(String? token) {
    _token = token;
  }

  /// Clears the stored token (e.g. on logout).
  void clearToken() {
    _token = null;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Attach authorization bearer token if active
    if (_token != null && _token!.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $_token';
    }

    options.headers['Accept'] = 'application/json';
    options.headers['Content-Type'] = 'application/json';

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Clean token on 401 authentication expiration/failure
    if (err.response?.statusCode == 401) {
      clearToken();
      // In a real application, you might trigger a redirect to login screen here via EventBus or Bloc
    }
    super.onError(err, handler);
  }
}
