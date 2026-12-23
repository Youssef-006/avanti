import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> signIn(String email, String password) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<User> register(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user!;
  }

  Future<void> sendVerification() async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(code: 'user-token-expired');
    }
    await user.sendEmailVerification();
  }

  Future<bool> refreshVerification(String uid) async {
    final user = currentUser;
    if (user == null || user.uid != uid) return false;
    await user.reload();
    final refreshedUser = currentUser;
    if (refreshedUser == null || refreshedUser.uid != uid) return false;
    if (!refreshedUser.emailVerified) return false;

    // Firestore rules read the email_verified claim from the Firebase ID token.
    await refreshedUser.getIdToken(true);
    return currentUser?.uid == uid;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  static String errorMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-login-credentials':
        return 'Check your email and password and try again.';
      case 'invalid-email':
        return 'Enter a valid email address.';
      case 'email-already-in-use':
        return 'An account already exists for this email. Try signing in.';
      case 'weak-password':
        return 'Choose a stronger password with at least 6 characters.';
      case 'network-request-failed':
        return 'Check your internet connection and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-token-expired':
        return 'Your session expired. Log out and sign in again.';
      case 'operation-not-allowed':
        return 'Email and password authentication is currently unavailable.';
      default:
        return 'The authentication request failed. Please try again.';
    }
  }
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email.';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Enter a valid email address.';
  }
  return null;
}

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Enter your full name.';
  if (name.length > 80) return 'Use 80 characters or fewer.';
  return null;
}
