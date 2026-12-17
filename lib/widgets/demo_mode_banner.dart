import 'package:material_ui/material_ui.dart';

/// Shown on the login screen when the app runs without a Firebase project.
class DemoModeBanner extends StatelessWidget {
  const DemoModeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colours = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colours.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Demo mode: no Firebase project is configured, so accounts and records are '
        'kept in memory. Add android/app/google-services.json and restart to use the '
        'real backend.',
        style: TextStyle(color: colours.onTertiaryContainer, fontSize: 12),
      ),
    );
  }
}
