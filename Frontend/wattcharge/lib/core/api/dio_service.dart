import 'package:dio/dio.dart';
import 'api_constants.dart';
import 'api_interceptor.dart';

class DioService {
  late final Dio dio;
  final ApiInterceptor interceptor = ApiInterceptor();

  DioService() {
    // Configure default networking settings
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // Apply interceptors
    dio.interceptors.addAll([
      interceptor,
      // Logger interceptor to output network requests/responses to terminal in debug mode
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
      ),
    ]);
  }

  /// Sets the JWT token for authorization headers.
  void setToken(String token) {
    interceptor.setToken(token);
  }

  /// Clears the authorization token from headers.
  void clearToken() {
    interceptor.clearToken();
  }
}
