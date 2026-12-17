import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';

/// The real implementation, backed by Firebase Authentication.
///
/// Every Firebase error is translated into one sentence a user can act on, because the
/// raw exception codes are not something to show on a login screen.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  AppUser? get currentUser {
    final User? user = _auth.currentUser;
    if (user == null) {
      return null;
    }
    return AppUser(uid: user.uid, email: user.email ?? '');
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _toAppUser(credential.user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      return _toAppUser(credential.user);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_messageFor(error));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  AppUser _toAppUser(User? user) {
    if (user == null) {
      throw const AuthFailure(
        'The account could not be opened. Please try again.',
      );
    }
    return AppUser(uid: user.uid, email: user.email ?? '');
  }

  /// Maps the Firebase error codes the login and sign-up screens can hit.
  String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address does not look right.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'The email or the password is not correct.';
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'weak-password':
        return 'Use a password with at least six characters.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
