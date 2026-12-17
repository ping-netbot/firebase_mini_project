import 'package:firebase_core/firebase_core.dart';

import 'app_services.dart';
import 'auth_service.dart';
import 'demo_auth_service.dart';
import 'firebase_auth_service.dart';
import 'profile_repository.dart';

/// Builds the services once at start up.
///
/// If Firebase is not configured (no google-services.json, or the platform cannot
/// initialise it), the app falls back to the in-memory services and reports demo mode,
/// so the screens can still be reviewed. The fallback is announced in the UI, never
/// silent.
class ServiceLocator {
  const ServiceLocator._();

  static Future<AppServices> build() async {
    try {
      await Firebase.initializeApp();
      return AppServices(
        auth: FirebaseAuthService(),
        profiles: FirestoreProfileRepository(),
        isDemoMode: false,
      );
    } catch (_) {
      return AppServices(
        auth: DemoAuthService(),
        profiles: InMemoryProfileRepository(),
        isDemoMode: true,
      );
    }
  }

  /// The services the widget tests use.
  static AppServices forTesting({
    AuthService? auth,
    ProfileRepository? profiles,
  }) {
    return AppServices(
      auth: auth ?? DemoAuthService(),
      profiles: profiles ?? InMemoryProfileRepository(),
      isDemoMode: true,
    );
  }
}
