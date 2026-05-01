import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthManager extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = true;
  bool isLoggedIn = false;
  bool profileExists = false;
  bool hasError = false;

  // 🔥 Prevent duplicate auth processing
  bool _isProcessing = false;

  // 🔥 Prevent same user event loops
  String? _lastProcessedUid;

  AuthManager() {
    _auth.authStateChanges().listen(_handleAuthChange);
  }

  /////////////////////////////////////////////////////////////
  // 🔄 HANDLE AUTH STATE CHANGES
  /////////////////////////////////////////////////////////////
  Future<void> _handleAuthChange(User? user) async {
    // 🔥 Prevent duplicate events
    if (_isProcessing) return;

    // 🔥 Ignore same-user duplicate auth refresh
    if (user != null && _lastProcessedUid == user.uid && isLoggedIn) {
      return;
    }

    _isProcessing = true;

    try {
      _setLoading(true);

      // 🚪 Logged out
      if (user == null) {
        _lastProcessedUid = null;
        _resetState();
        return;
      }

      // 🔥 Mark this user handled
      _lastProcessedUid = user.uid;

      // 🔥 Allow auth session to settle
      await user.reload();

      isLoggedIn = true;

      // 🔍 Check profile
      final doc = await _getUserWithRetry(user.uid);

      if (doc == null || !doc.exists) {
        // allow access (profile may still be creating)
        profileExists = true;
        hasError = false;

        if (kDebugMode) {
          debugPrint("Profile still syncing. Access allowed.");
        }
      } else {
        profileExists = true;
        hasError = false;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("AuthManager Error: $e");
      }

      hasError = true;
      profileExists = false;
    } finally {
      _isProcessing = false;
      _setLoading(false);
    }
  }

  /////////////////////////////////////////////////////////////
  // 🔁 FIRESTORE PROFILE CHECK
  /////////////////////////////////////////////////////////////
  Future<DocumentSnapshot?> _getUserWithRetry(String uid) async {
    const maxAttempts = 3;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final doc = await _firestore.collection('users').doc(uid).get();

        if (doc.exists) {
          return doc;
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint("Firestore attempt $attempt failed: $e");
        }
      }

      await Future.delayed(Duration(milliseconds: 300 * attempt));
    }

    return null;
  }

  /////////////////////////////////////////////////////////////
  // 🔐 EMAIL LOGIN
  /////////////////////////////////////////////////////////////
  Future<void> login(String email, String password) async {
    try {
      _setLoading(true);

      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
    } catch (e) {
      hasError = true;
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /////////////////////////////////////////////////////////////
  // 🧠 HELPERS
  /////////////////////////////////////////////////////////////
  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _resetState() {
    isLoggedIn = false;
    profileExists = false;
    hasError = false;

    _setLoading(false);
  }
}
