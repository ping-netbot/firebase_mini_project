import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/service_locator.dart';

/// Entry point. Firebase is initialised here; if it cannot be, the app still starts in
/// demo mode so the screens can be reviewed.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await ServiceLocator.build();
  runApp(FirebaseMiniApp(services: services));
}
