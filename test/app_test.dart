import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:firebase_mini_project/app.dart';
import 'package:firebase_mini_project/models/profile_record.dart';
import 'package:firebase_mini_project/screens/home_screen.dart';
import 'package:firebase_mini_project/screens/profiles_list_screen.dart';
import 'package:firebase_mini_project/services/app_services.dart';
import 'package:firebase_mini_project/services/demo_auth_service.dart';
import 'package:firebase_mini_project/services/profile_repository.dart';

AppServices _services({List<ProfileRecord>? seed}) {
  return AppServices(
    auth: DemoAuthService(),
    profiles: InMemoryProfileRepository(seed),
    isDemoMode: true,
  );
}

void main() {
  group('the demo authentication service', () {
    test('signs the demo account in', () async {
      final DemoAuthService auth = DemoAuthService();
      final user = await auth.signIn(
        email: 'demo@example.com',
        password: 'password123',
      );

      expect(user.email, 'demo@example.com');
      expect(auth.currentUser, isNotNull);
    });

    test('rejects a wrong password', () async {
      final DemoAuthService auth = DemoAuthService();
      expect(
        () => auth.signIn(email: 'demo@example.com', password: 'nope'),
        throwsA(isA<Exception>()),
      );
    });

    test('creates a new account and refuses a duplicate', () async {
      final DemoAuthService auth = DemoAuthService();
      await auth.signUp(email: 'new@example.com', password: 'secret123');

      expect(
        () => auth.signUp(email: 'new@example.com', password: 'secret123'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('the profile repository', () {
    test('saves a record and returns it from fetchAll', () async {
      final InMemoryProfileRepository repository = InMemoryProfileRepository();
      await repository.save(
        const ProfileRecord(id: '', name: 'Sara', age: 29, hobby: 'Painting'),
      );

      final List<ProfileRecord> records = await repository.fetchAll();
      expect(records.length, 1);
      expect(records.first.name, 'Sara');
      expect(records.first.age, 29);
      expect(records.first.hobby, 'Painting');
    });

    test('a record reads back from its Firestore map', () {
      final ProfileRecord record = ProfileRecord.fromMap(
        'abc',
        <String, dynamic>{'name': 'Omar', 'age': 34, 'hobby': 'Cycling'},
      );

      expect(record.id, 'abc');
      expect(record.toMap()['name'], 'Omar');
    });
  });

  group('the screens', () {
    testWidgets('a valid sign in opens the home screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(FirebaseMiniApp(services: _services()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'demo@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Add a profile'), findsOneWidget);
    });

    testWidgets(
      'a wrong password shows the error banner and stays on the form',
      (WidgetTester tester) async {
        await tester.pumpWidget(FirebaseMiniApp(services: _services()));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).first,
          'demo@example.com',
        );
        await tester.enterText(
          find.byType(TextFormField).last,
          'wrong-password',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
        await tester.pumpAndSettle();

        expect(
          find.text('The email or the password is not correct.'),
          findsOneWidget,
        );
        expect(find.byType(HomeScreen), findsNothing);
      },
    );

    testWidgets('the form saves a profile and the display page lists it', (
      WidgetTester tester,
    ) async {
      final AppServices services = _services();
      await tester.pumpWidget(FirebaseMiniApp(services: services));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'demo@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add a profile'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Mona');
      await tester.enterText(find.byType(TextFormField).at(1), '27');
      await tester.enterText(find.byType(TextFormField).at(2), 'Photography');
      await tester.tap(find.widgetWithText(FilledButton, 'Save to Firestore'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show saved profiles'));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilesListScreen), findsOneWidget);
      expect(find.text('Mona'), findsOneWidget);
      expect(find.text('Age 27  ·  Photography'), findsOneWidget);
    });

    testWidgets('the form refuses an age that is not a number', (
      WidgetTester tester,
    ) async {
      final AppServices services = _services();
      await tester.pumpWidget(FirebaseMiniApp(services: services));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).first,
        'demo@example.com',
      );
      await tester.enterText(find.byType(TextFormField).last, 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add a profile'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Mona');
      await tester.enterText(find.byType(TextFormField).at(1), 'twenty');
      await tester.enterText(find.byType(TextFormField).at(2), 'Photography');
      await tester.tap(find.widgetWithText(FilledButton, 'Save to Firestore'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter the age as a number'), findsOneWidget);
    });
  });
}
