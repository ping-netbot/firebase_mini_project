import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:firebase_mini_project/screens/login_screen.dart';
import 'package:firebase_mini_project/models/profile_record.dart';
import 'package:firebase_mini_project/screens/home_screen.dart';
import 'package:firebase_mini_project/screens/profile_form_screen.dart';
import 'package:firebase_mini_project/screens/profiles_list_screen.dart';
import 'package:firebase_mini_project/services/app_services.dart';
import 'package:firebase_mini_project/services/demo_auth_service.dart';
import 'package:firebase_mini_project/services/profile_repository.dart';

const List<ProfileRecord> _seedRecords = <ProfileRecord>[
  ProfileRecord(id: 'demo-1', name: 'Mona Adel', age: 27, hobby: 'Photography'),
  ProfileRecord(id: 'demo-2', name: 'Omar Hany', age: 34, hobby: 'Cycling'),
  ProfileRecord(id: 'demo-3', name: 'Sara Fathy', age: 29, hobby: 'Painting'),
];

AppServices _services() {
  return AppServices(
    auth: DemoAuthService(),
    profiles: InMemoryProfileRepository(_seedRecords),
    isDemoMode: true,
  );
}

/// Loads the text and icon fonts so the captured images are readable.
Future<void> _loadFonts() async {
  final FontLoader textLoader = FontLoader('AppFont')
    ..addFont(_fontData('test/fonts/AppFont.ttf'));
  await textLoader.load();

  final FontLoader iconLoader = FontLoader('MaterialIcons')
    ..addFont(_fontData('test/fonts/MaterialIcons-Regular.otf'));
  await iconLoader.load();
}

Future<ByteData> _fontData(String path) async {
  final Uint8List bytes = await File(path).readAsBytes();
  return ByteData.view(bytes.buffer);
}

Widget _app(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'AppFont',
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E5AAC)),
    ),
    home: home,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('capture the login screen', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(LoginScreen(services: _services())));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/login.png'),
    );
  });

  testWidgets('capture the home screen after a sign in', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    final AppServices services = _services();
    await services.auth.signIn(
      email: 'demo@example.com',
      password: 'password123',
    );
    await tester.pumpWidget(_app(HomeScreen(services: services)));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home.png'),
    );
  });

  testWidgets('capture the profile form', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(ProfileFormScreen(services: _services())));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Mona Adel');
    await tester.enterText(find.byType(TextFormField).at(1), '27');
    await tester.enterText(find.byType(TextFormField).at(2), 'Photography');
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profile_form.png'),
    );
  });

  testWidgets('capture the saved profiles page', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 860));
    await tester.pumpWidget(_app(ProfilesListScreen(services: _services())));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profiles_list.png'),
    );
  });
}
