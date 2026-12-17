import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import 'login_screen.dart';
import 'profile_form_screen.dart';
import 'profiles_list_screen.dart';

/// The screen a signed-in user lands on: the two Firestore actions and a sign out.
class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.services, super.key});

  final AppServices services;

  /// Signs out and returns to the login page.
  Future<void> _signOut(BuildContext context) async {
    await services.auth.signOut();
    if (!context.mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => LoginScreen(services: services),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String email = services.auth.currentUser?.email ?? 'signed in';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _signOut(context),
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Text('Signed in as', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(email, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 28),
            _HomeAction(
              icon: Icons.edit_note,
              title: 'Add a profile',
              subtitle: 'Name, age and favourite hobby, saved to Firestore',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      ProfileFormScreen(services: services),
                ),
              ),
            ),
            _HomeAction(
              icon: Icons.people_outline,
              title: 'Saved profiles',
              subtitle: 'Every record stored in the collection',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) =>
                      ProfilesListScreen(services: services),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tappable card on the home screen.
class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
