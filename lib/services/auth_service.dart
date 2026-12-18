import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthResult {
  final bool success;
  final String? uid;
  final String? name;
  final String? email;
  final String? error;
  final bool isLocalMode;

  const AuthResult({
    required this.success,
    this.uid,
    this.name,
    this.email,
    this.error,
    this.isLocalMode = false,
  });
}

class AuthService {
  static bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseAuth? get _auth =>
      isFirebaseAvailable ? FirebaseAuth.instance : null;

  User? get currentFirebaseUser => _auth?.currentUser;

  Future<AuthResult> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) {
      return AuthResult(
        success: true,
        uid: 'local_${email.trim().toLowerCase().hashCode}',
        name: name.trim(),
        email: email.trim(),
        isLocalMode: true,
      );
    }

    try {
      final cred = await _auth!.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      return AuthResult(
        success: true,
        uid: cred.user?.uid,
        name: name.trim(),
        email: cred.user?.email ?? email.trim(),
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _friendlyError(e));
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) {
      return AuthResult(
        success: true,
        uid: 'local_${email.trim().toLowerCase().hashCode}',
        email: email.trim(),
        isLocalMode: true,
      );
    }

    try {
      final cred = await _auth!.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult(
        success: true,
        uid: cred.user?.uid,
        name: cred.user?.displayName ?? 'Explorer',
        email: cred.user?.email ?? email.trim(),
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _friendlyError(e));
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> signInWithGoogle() async {
    if (!isFirebaseAvailable) {
      return const AuthResult(
        success: false,
        isLocalMode: true,
        error:
            'Google Sign-In requires Firebase configuration (google-services.json). Use Local Mode or configure Firebase first.',
      );
    }

    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return const AuthResult(success: false, error: 'Sign-in cancelled.');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await _auth!.signInWithCredential(credential);
      return AuthResult(
        success: true,
        uid: cred.user?.uid,
        name: cred.user?.displayName ?? googleUser.displayName ?? 'Explorer',
        email: cred.user?.email ?? googleUser.email,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _friendlyError(e));
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> updateDisplayName(String newName) async {
    if (!isFirebaseAvailable || _auth?.currentUser == null) {
      return AuthResult(success: true, name: newName, isLocalMode: true);
    }
    try {
      await _auth!.currentUser!.updateDisplayName(newName.trim());
      return AuthResult(success: true, name: newName.trim());
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> requestEmailChange(String newEmail) async {
    if (!isFirebaseAvailable || _auth?.currentUser == null) {
      return const AuthResult(
        success: false,
        isLocalMode: true,
        error: 'Email verification requires an active Firebase account.',
      );
    }
    try {
      await _auth!.currentUser!.verifyBeforeUpdateEmail(newEmail.trim());
      return AuthResult(success: true, email: newEmail.trim());
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _friendlyError(e));
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<AuthResult> sendPasswordReset(String email) async {
    if (!isFirebaseAvailable) {
      return const AuthResult(
        success: false,
        isLocalMode: true,
        error: 'Password reset emails require Firebase configuration.',
      );
    }
    try {
      await _auth!.sendPasswordResetEmail(email: email.trim());
      return const AuthResult(success: true);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _friendlyError(e));
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  Future<void> signOut() async {
    if (!isFirebaseAvailable) return;
    try {
      await GoogleSignIn().signOut();
    } catch (e) {
      debugPrint('Google signOut note: $e');
    }
    await _auth?.signOut();
  }

  Future<AuthResult> deleteAccount() async {
    if (!isFirebaseAvailable || _auth?.currentUser == null) {
      return const AuthResult(success: true, isLocalMode: true);
    }
    try {
      await _auth!.currentUser!.delete();
      return const AuthResult(success: true);
    } on FirebaseAuthException catch (e) {
      return AuthResult(success: false, error: _friendlyError(e));
    } catch (e) {
      return AuthResult(success: false, error: e.toString());
    }
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'requires-recent-login':
        return 'Please sign in again before performing this sensitive action.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
