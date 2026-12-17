/// The signed-in user, reduced to what the app shows.
class AppUser {
  const AppUser({required this.uid, required this.email});

  final String uid;
  final String email;
}

/// The error the screens show when a sign-in or sign-up fails.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The authentication contract. The Firebase implementation and the in-memory demo
/// implementation both satisfy it, which is what lets the tests run without a project.
abstract class AuthService {
  /// The user signed in right now, or null.
  AppUser? get currentUser;

  /// Signs an existing user in with email and password.
  Future<AppUser> signIn({required String email, required String password});

  /// Creates a new account with email and password.
  Future<AppUser> signUp({required String email, required String password});

  /// Signs the current user out.
  Future<void> signOut();
}
