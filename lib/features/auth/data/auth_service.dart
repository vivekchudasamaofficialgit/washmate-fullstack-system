import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /////////////////////////////////////////////////////////////
  // 🔹 GOOGLE SIGN IN (FINAL STABLE VERSION)
  /////////////////////////////////////////////////////////////
  Future<UserCredential> signInWithGoogle() async {
    try {
      // 🔥 Prevent cached Google session mismatch
      await _googleSignIn.signOut();

      final googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw FirebaseAuthException(
          code: "google-cancelled",
          message: "Google sign-in cancelled.",
        );
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      try {
        // 🔥 Sign in to Firebase
        final userCredential = await _auth.signInWithCredential(credential);

        // 🔥 Let Firebase fully settle user session
        await userCredential.user?.reload();

        // 🔥 Ensure Firestore profile exists BEFORE UI flow
        await _createOrGetProfile(userCredential.user);

        // 🔥 Tiny settle delay (prevents auth listener race)
        await Future.delayed(const Duration(milliseconds: 400));

        return userCredential;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'account-exists-with-different-credential') {
          throw FirebaseAuthException(
            code: 'link-required',
            message:
                'Account already exists with email. Login with email/password first.',
          );
        }

        rethrow;
      }
    } on FirebaseAuthException {
      rethrow;
    } catch (_) {
      throw FirebaseAuthException(
        code: "google-sign-in-failed",
        message: "Google sign-in failed.",
      );
    }
  }

  /////////////////////////////////////////////////////////////
  // 🔹 EMAIL REGISTER
  /////////////////////////////////////////////////////////////
  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password.trim(),
    );

    await _createOrGetProfile(credential.user);

    return credential;
  }

  /////////////////////////////////////////////////////////////
  // 🔹 EMAIL LOGIN
  /////////////////////////////////////////////////////////////
  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim().toLowerCase(),
      password: password.trim(),
    );

    await _createOrGetProfile(credential.user);

    return credential;
  }

  /////////////////////////////////////////////////////////////
  // 🔹 LINK GOOGLE AFTER EMAIL LOGIN
  /////////////////////////////////////////////////////////////
  Future<void> linkGoogleToCurrentUser() async {
    final user = _auth.currentUser;

    if (user == null) return;

    final googleUser = await _googleSignIn.signIn();

    if (googleUser == null) return;

    final googleAuth = await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    await user.linkWithCredential(credential);
  }

  /////////////////////////////////////////////////////////////
  // 🔹 PROFILE CREATION (ATOMIC)
  /////////////////////////////////////////////////////////////
  Future<void> _createOrGetProfile(User? user) async {
    if (user == null) return;

    final docRef = _firestore.collection('users').doc(user.uid);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (snapshot.exists) return;

      final displayName = user.displayName ?? "";

      final nameParts = displayName.trim().split(" ");

      String firstName = "";
      String lastName = "";

      if (nameParts.isNotEmpty) {
        firstName = nameParts.first;

        if (nameParts.length > 1) {
          lastName = nameParts.sublist(1).join(" ");
        }
      }

      transaction.set(docRef, {
        'firstName': firstName,
        'lastName': lastName,
        'email': user.email,
        'phoneNumber': user.phoneNumber,
        'photoUrl': user.photoURL,
        'provider': user.providerData.isNotEmpty
            ? user.providerData.first.providerId
            : 'google',
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /////////////////////////////////////////////////////////////
  // 🔹 LOGOUT
  /////////////////////////////////////////////////////////////
  Future<void> logout() async {
    await _googleSignIn.signOut();

    await _auth.signOut();
  }
}
