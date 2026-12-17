import 'package:material_ui/material_ui.dart';

import '../services/app_services.dart';
import '../services/auth_service.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/demo_mode_banner.dart';
import '../widgets/error_banner.dart';
import '../widgets/primary_button.dart';
import 'home_screen.dart';
import 'sign_up_screen.dart';

/// Phase 1: the login page. Email and password, a sign-in button that opens the home
/// screen, and a second button for people who have no account yet.
class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.services, super.key});

  final AppServices services;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isBusy = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Signs in through Firebase Authentication and opens the home screen.
  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });
    try {
      await widget.services.auth.signIn(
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

  void _openSignUp() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            SignUpScreen(services: widget.services),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              if (widget.services.isDemoMode) const DemoModeBanner(),
              const SizedBox(height: 8),
              Text(
                'Welcome back',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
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
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Sign in',
                icon: Icons.login,
                isBusy: _isBusy,
                onPressed: _signIn,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _openSignUp,
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
