import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../../data/models/user_model.dart';
import '../../core/network/dio_client.dart';
import '../../core/network/api_config.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isGuest;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  AuthState({
    this.isAuthenticated = false,
    this.isGuest = false,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isGuest,
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState()) {
    ApiConfig.printConfig();
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('🔐 Attempting login with: $email');
      
      final response = await DioClient.instance.post('/login', data: {
        'email': email,
        'password': password,
      });

      print('✅ Login successful!');
      print('User: ${response.data['user']['name']}');

      final userData = response.data['user'];
      final token = response.data['token'];

      final user = UserModel.fromJson(userData);

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
      print('💾 Token saved: ${token.substring(0, 20)}...');

      state = state.copyWith(
        isAuthenticated: true,
        isGuest: false,
        user: user,
        isLoading: false,
      );

      return true;
    } on DioException catch (e) {
      print('❌ Login failed!');
      
      String errorMessage = 'Login failed';
      
      if (e.response != null) {
        print('Response status: ${e.response?.statusCode}');
        print('Response data: ${e.response?.data}');
        errorMessage = e.response?.data['message'] ?? 'Invalid credentials';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        errorMessage = 'Connection timeout - server not responding';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Cannot connect to server at ${ApiConfig.baseUrl}';
        print('💡 Make sure Laravel is running: php artisan serve');
      } else {
        errorMessage = e.message ?? 'Network error';
      }

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    } catch (e) {
      print('❌ Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred',
      );
      return false;
    }
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('📝 Attempting registration: $email');
      
      final response = await DioClient.instance.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      });

      print('✅ Registration successful!');

      final userData = response.data['user'];
      final token = response.data['token'];

      final user = UserModel.fromJson(userData);

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);

      state = state.copyWith(
        isAuthenticated: true,
        isGuest: false,
        user: user,
        isLoading: false,
      );

      return true;
    } on DioException catch (e) {
      String errorMessage = 'Registration failed';
      
      if (e.response != null) {
        final errors = e.response?.data['errors'];
        if (errors != null && errors is Map) {
          errorMessage = errors.values.first[0];
        } else {
          errorMessage = e.response?.data['message'] ?? 'Registration failed';
        }
      }

      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  void loginAsGuest() {
    print('👤 Logging in as guest');
    final guestUser = UserModel(
      name: 'Guest User',
      email: 'guest@example.com',
    );

    state = state.copyWith(
      isAuthenticated: true,
      isGuest: true,
      user: guestUser,
    );
  }

  Future<void> logout() async {
    print('👋 Logging out...');
    try {
      await DioClient.instance.post('/logout');
    } catch (e) {
      print('Logout error (non-critical): $e');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    
    DioClient.clearInstance();

    state = AuthState();
    print('✅ Logged out successfully');
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});