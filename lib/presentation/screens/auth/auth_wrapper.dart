import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import '../main_screen.dart';

/// AuthWrapper determines which screen to show based on authentication state
/// - If authenticated -> Show MainScreen
/// - If not authenticated -> Show LoginScreen
class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    // Show main app if authenticated
    if (authState.isAuthenticated) {
      return const MainScreen();
    }

    // Show login screen if not authenticated
    return const LoginScreen();
  }
}