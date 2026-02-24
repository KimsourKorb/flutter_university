import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class DioClient {
  static Dio? _dio;

  static Dio get instance {
    if (_dio == null) {
      _dio = Dio(
        BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: ApiConfig.timeout,
          receiveTimeout: ApiConfig.timeout,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );

      // Add interceptor for authentication and logging
      _dio!.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final prefs = await SharedPreferences.getInstance();
            final token = prefs.getString('auth_token');
            
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            
            print('🌐 ${options.method} ${options.path}');
            return handler.next(options);
          },
          onResponse: (response, handler) {
            print('✅ ${response.statusCode} - ${response.requestOptions.path}');
            return handler.next(response);
          },
          onError: (error, handler) {
            print('❌ Error: ${error.response?.statusCode}');
            print('   URL: ${error.requestOptions.path}');
            print('   Message: ${error.message}');
            if (error.response?.data != null) {
              print('   Data: ${error.response?.data}');
            }
            return handler.next(error);
          },
        ),
      );
    }

    return _dio!;
  }

  static void clearInstance() {
    _dio = null;
  }
}