import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/login_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/logic/auth_manager.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AuthManager, AuthState>(
      selector: (_, auth) => AuthState(
        isLoading: auth.isLoading,
        isLoggedIn: auth.isLoggedIn,
        profileExists: auth.profileExists,
        hasError: auth.hasError,
      ),
      builder: (context, state, child) {
        ///////////////////////////////////////////////////////
        // 🔄 LOADING
        ///////////////////////////////////////////////////////
        if (state.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        ///////////////////////////////////////////////////////
        // ❌ NOT LOGGED IN
        ///////////////////////////////////////////////////////
        if (!state.isLoggedIn) {
          return const LoginScreen();
        }

        ///////////////////////////////////////////////////////
        // 🔥 USER LOGGED IN → NEVER BLOCK HERE
        ///////////////////////////////////////////////////////
        // Even if Firestore profile is still syncing,
        // allow user into app.
        if (state.isLoggedIn) {
          return const HomeScreen();
        }

        ///////////////////////////////////////////////////////
        // ❌ FALLBACK
        ///////////////////////////////////////////////////////
        return const LoginScreen();
      },
    );
  }
}

/////////////////////////////////////////////////////////////
// STATE MODEL
/////////////////////////////////////////////////////////////
class AuthState {
  final bool isLoading;
  final bool isLoggedIn;
  final bool profileExists;
  final bool hasError;

  const AuthState({
    required this.isLoading,
    required this.isLoggedIn,
    required this.profileExists,
    required this.hasError,
  });
}
