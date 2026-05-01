import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/auth_manager.dart';
import '../data/auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;

  /////////////////////////////////////////////////////////////
  // 🔹 GOOGLE SIGN IN
  /////////////////////////////////////////////////////////////
  Future<void> _handleGoogleSignIn() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      await _authService.signInWithGoogle();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = "Something went wrong.";

      if (e.code == "google-cancelled") {
        message = "Google sign-in cancelled.";
      } else if (e.code == "network-request-failed") {
        message = "Check your internet connection.";
      } else if (e.code == "link-required") {
        message = "Account already exists.\nLogin with email to link Google.";
      }

      _showError(message);
    } catch (_) {
      if (!mounted) return;
      _showError("Login failed. Please try again.");
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  /////////////////////////////////////////////////////////////
  // 🔹 EMAIL LOGIN
  /////////////////////////////////////////////////////////////
  Future<void> _handleEmailLogin() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // ✅ Validation
    if (email.isEmpty || password.isEmpty) {
      _showError("Please fill all fields");
      return;
    }

    if (!email.contains("@")) {
      _showError("Enter a valid email");
      return;
    }

    if (password.length < 6) {
      _showError("Password must be at least 6 characters");
      return;
    }

    setState(() => isLoading = true);

    try {
      await context.read<AuthManager>().login(email, password);
    } on FirebaseAuthException catch (e) {
      String message = "Login failed";

      switch (e.code) {
        case 'user-not-found':
          message = "No account found with this email";
          break;
        case 'wrong-password':
          message = "Incorrect password";
          break;
        case 'invalid-email':
          message = "Invalid email format";
          break;
        case 'network-request-failed':
          message = "No internet connection";
          break;
      }

      if (!mounted) return;
      _showError(message);
    } catch (_) {
      if (!mounted) return;
      _showError("Something went wrong");
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  /////////////////////////////////////////////////////////////
  // 🔹 REGISTER NAVIGATION
  /////////////////////////////////////////////////////////////
  Future<void> _goToRegister() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully")),
      );
    }
  }

  /////////////////////////////////////////////////////////////
  // 🔹 ERROR HANDLER
  /////////////////////////////////////////////////////////////
  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /////////////////////////////////////////////////////////////
  // 🔹 CLEANUP
  /////////////////////////////////////////////////////////////
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  /////////////////////////////////////////////////////////////
  // 🔹 UI
  /////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🔵 Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1E3A8A),
                  Color(0xFF2563EB),
                  Color(0xFF3B82F6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 80),

                  const Icon(
                    Icons.local_laundry_service_rounded,
                    size: 75,
                    color: Colors.white,
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    "WashMate",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Smart Laundry Starts Here",
                    style: TextStyle(fontSize: 15, color: Colors.white70),
                  ),

                  const SizedBox(height: 60),

                  // 🔳 Card
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: "Email",
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          decoration: InputDecoration(
                            labelText: "Password",
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton.icon(
                            onPressed: isLoading ? null : _handleEmailLogin,
                            icon: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.lock_open,
                                    color: Colors.white,
                                  ),
                            label: Text(
                              isLoading ? "Logging..." : "Login",
                              style: const TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black87,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        Row(
                          children: const [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Text("OR"),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),

                        const SizedBox(height: 25),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton.icon(
                            onPressed: isLoading ? null : _handleGoogleSignIn,
                            icon: const Icon(Icons.login, color: Colors.white),
                            label: const Text(
                              "Continue with Google",
                              style: TextStyle(color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black87,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextButton(
                          onPressed: _goToRegister,
                          child: const Text(
                            "Don't have an account? Create one",
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
