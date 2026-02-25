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
      final user = UserModel.fromJson(response.data['user']);
      final token = response.data['token'] as String;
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
      print('❌ Login failed!');
      String msg = 'Login failed';
      if (e.response != null) {
        msg = e.response?.data['message'] ?? 'Invalid credentials';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        msg = 'Connection timeout - server not responding';
      } else if (e.type == DioExceptionType.connectionError) {
        msg = 'Cannot connect to server at ${ApiConfig.baseUrl}';
      } else {
        msg = e.message ?? 'Network error';
      }
      state = state.copyWith(isLoading: false, error: msg);
      return false;
    } catch (e) {
      state = state.copyWith(
          isLoading: false, error: 'An unexpected error occurred');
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
      final response = await DioClient.instance.post('/register', data: {
        'name': name,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      });
      final user = UserModel.fromJson(response.data['user']);
      final token = response.data['token'] as String;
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
      String msg = 'Registration failed';
      if (e.response != null) {
        final errors = e.response?.data['errors'];
        if (errors != null && errors is Map) {
          msg = (errors.values.first as List).first.toString();
        } else {
          msg = e.response?.data['message'] ?? 'Registration failed';
        }
      }
      state = state.copyWith(isLoading: false, error: msg);
      return false;
    }
  }

  // ── Update name / phone ───────────────────────────────────────────────────
  Future<bool> updateProfile({
    required String name,
    String? phone,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response =
          await DioClient.instance.put('/user/profile', data: {
        'name': name,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      });
      final user = UserModel.fromJson(response.data);
      state = state.copyWith(isLoading: false, user: user);
      return true;
    } on DioException catch (e) {
      final msg =
          e.response?.data['message'] ?? 'Failed to update profile';
      state = state.copyWith(isLoading: false, error: msg);
      return false;
    }
  }

  // ── Update interests ──────────────────────────────────────────────────────
  Future<bool> updateInterests(List<String> interests) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response =
          await DioClient.instance.put('/user/profile', data: {
        'interests': interests,
      });
      final user = UserModel.fromJson(response.data);
      state = state.copyWith(isLoading: false, user: user);
      return true;
    } on DioException catch (e) {
      final msg =
          e.response?.data['message'] ?? 'Failed to update interests';
      state = state.copyWith(isLoading: false, error: msg);
      return false;
    }
  }

  void loginAsGuest() {
    state = state.copyWith(
      isAuthenticated: true,
      isGuest: true,
      user: UserModel(name: 'Guest User', email: 'guest@example.com'),
    );
  }

  Future<void> logout() async {
    try {
      await DioClient.instance.post('/logout');
    } catch (e) {
      print('Logout error (non-critical): $e');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    DioClient.clearInstance();
    state = AuthState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier());