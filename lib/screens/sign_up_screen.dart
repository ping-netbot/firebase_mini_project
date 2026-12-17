import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';
import 'home_screen.dart';

/// The sign-up page the login screen links to: an email, a password and a confirmation.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _isBusy = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Creates the account with Firebase Authentication and opens the home screen.
  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      await widget.services.auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) {
        return;
      }
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              HomeScreen(services: widget.services),
        ),
      );
    } on AuthFailure catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isBusy = false;
        _errorMessage = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create an account')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              const SizedBox(height: 8),
              if (_errorMessage != null) ErrorBanner(message: _errorMessage!),
              AppTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              AppTextField(
                controller: _passwordController,
                label: 'Password',
                icon: Icons.lock_outline,
                obscureText: true,
                validator: Validators.password,
              ),
              AppTextField(
                controller: _confirmController,
                label: 'Confirm password',
                icon: Icons.lock_reset_outlined,
                obscureText: true,
                validator: (String? value) =>
                    Validators.confirmPassword(value, _passwordController.text),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Create account',
                icon: Icons.person_add_alt,
                isBusy: _isBusy,
                onPressed: _signUp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
