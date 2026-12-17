import 'package:material_ui/material_ui.dart';

import '../models/profile_record.dart';
import '../services/app_services.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';
import 'profiles_list_screen.dart';

/// Phase 2: the input form. Name, age and favourite hobby, with a button that writes the
/// record to Firestore and a button that opens the display page.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _hobbyController = TextEditingController();

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _hobbyController.dispose();
    super.dispose();
  }

  /// Writes the record to Firestore through the repository.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.services.profiles.save(
        ProfileRecord(
          id: '',
          name: _nameController.text.trim(),
          age: int.parse(_ageController.text.trim()),
          hobby: _hobbyController.text.trim(),
        ),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile saved'),
          duration: Duration(seconds: 2),
        ),
      );
      _nameController.clear();
      _ageController.clear();
      _hobbyController.clear();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _errorMessage = 'The profile could not be saved. Check the connection and try again.';
      });
    }
  }

  void _openSavedProfiles() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ProfilesListScreen(services: widget.services),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              if (_errorMessage != null) ErrorBanner(message: _errorMessage!),
              AppTextField(
                controller: _nameController,
                label: 'Name',
                icon: Icons.person_outline,
                validator: Validators.name,
              ),
              AppTextField(
                controller: _ageController,
                label: 'Age',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                validator: Validators.age,
              ),
              AppTextField(
                controller: _hobbyController,
                label: 'Favourite hobby',
                icon: Icons.sports_esports_outlined,
                validator: Validators.hobby,
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Save to Firestore',
                icon: Icons.cloud_upload_outlined,
                isBusy: _isSaving,
                onPressed: _save,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _openSavedProfiles,
                icon: const Icon(Icons.list_alt),
                label: const Text('Show saved profiles'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
