import 'auth_service.dart';

/// An in-memory stand-in used when Firebase is not configured, so the app can be
/// reviewed without a project. It never touches the network.
class DemoAuthService implements AuthService {
  DemoAuthService();

  final Map<String, String> _accounts = <String, String>{
    'demo@example.com': 'password123',
  };
  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final String key = email.trim().toLowerCase();
    if (_accounts[key] != password) {
      throw const AuthFailure('The email or the password is not correct.');
    }
    return _currentUser = AppUser(uid: key, email: key);
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    final String key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw const AuthFailure('An account already exists for that email.');
    }
    if (password.length < 6) {
      throw const AuthFailure('Use a password with at least six characters.');
    }
    _accounts[key] = password;
    return _currentUser = AppUser(uid: key, email: key);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
