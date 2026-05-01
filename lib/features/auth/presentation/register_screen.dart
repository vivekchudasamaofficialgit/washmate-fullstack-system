import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;

  // ============================================================
  // 🔹 REGISTER FUNCTION (FULLY IMPLEMENTED)
  // ============================================================
  Future<void> handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    setState(() => isLoading = true);

    try {
      final userCred = await _authService.registerWithEmail(
        email: email,
        password: password,
      );
      // SAVE TO FIRESTORE
      await FirebaseFirestore.instance
          .collection("users")
          .doc(userCred.user!.uid)
          .set({
            "uid": userCred.user!.uid,
            "firstName": firstNameController.text.trim(),
            "lastName": lastNameController.text.trim(),
            "email": email,
            "createdAt": FieldValue.serverTimestamp(),
          });

      // ✅ SUCCESS → Return to login (AuthWrapper will auto-route)
      if (!mounted) return;

      Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      String message = "Registration failed";

      switch (e.code) {
        case 'email-already-in-use':
          message = "Email already registered";
          break;
        case 'invalid-email':
          message = "Invalid email format";
          break;
        case 'weak-password':
          message = "Password is too weak";
          break;
        case 'network-request-failed':
          message = "No internet connection";
          break;
      }

      _showError(message);
    } catch (_) {
      _showError("Something went wrong");
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  // ============================================================
  // 🔹 VALIDATORS
  // ============================================================
  String? nameValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Required field";
    }
    if (value.trim().length < 2) {
      return "Enter valid name";
    }
    return null;
  }

  String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email required";
    }

    final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!regex.hasMatch(value.trim())) {
      return "Enter valid email";
    }

    return null;
  }

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Password required";
    }
    if (value.length < 6) {
      return "Minimum 6 characters required";
    }
    return null;
  }

  String? confirmPasswordValidator(String? value) {
    if (value != passwordController.text) {
      return "Passwords do not match";
    }
    return null;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ============================================================
  // 🔹 CLEANUP
  // ============================================================
  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // ============================================================
  // 🔹 UI
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1E3A8A),
                    Color(0xFF2563EB),
                    Color(0xFF3B82F6),
                  ],
                ),
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 60),

                    const Icon(
                      Icons.local_laundry_service_rounded,
                      size: 75,
                      color: Colors.white,
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 40),

                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: firstNameController,
                              validator: nameValidator,
                              decoration: const InputDecoration(
                                labelText: "First Name",
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: lastNameController,
                              validator: nameValidator,
                              decoration: const InputDecoration(
                                labelText: "Last Name",
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: emailController,
                              validator: emailValidator,
                              decoration: const InputDecoration(
                                labelText: "Email",
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: passwordController,
                              obscureText: obscurePassword,
                              validator: passwordValidator,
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
                            const SizedBox(height: 16),

                            TextFormField(
                              controller: confirmPasswordController,
                              obscureText: true,
                              validator: confirmPasswordValidator,
                              decoration: const InputDecoration(
                                labelText: "Confirm Password",
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 24),

                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : handleRegister,
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white,
                                      )
                                    : const Text("Register"),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
