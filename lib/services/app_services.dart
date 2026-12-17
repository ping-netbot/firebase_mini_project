import 'auth_service.dart';
import 'profile_repository.dart';

/// Carries the two services down the widget tree, so no screen constructs Firebase
/// objects itself and the tests can inject fakes.
class AppServices {
  const AppServices({
    required this.auth,
    required this.profiles,
    required this.isDemoMode,
  });

  final AuthService auth;
  final ProfileRepository profiles;

  /// True when Firebase is not configured and the in-memory services are in use.
  final bool isDemoMode;
}
