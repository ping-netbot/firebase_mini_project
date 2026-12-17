import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'services/app_services.dart';

/// The app shell. The services are injected so the tests can run without Firebase.
class FirebaseMiniApp extends StatelessWidget {
  const FirebaseMiniApp({required this.services, super.key});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase mini project',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5AAC)),
      ),
      home: LoginScreen(services: services),
    );
  }
}
