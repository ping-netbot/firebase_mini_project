/// The field validators shared by the login, sign-up and profile forms.
class Validators {
  const Validators._();

  /// An email must be present and contain an @.
  static String? email(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Please enter your email';
    }
    if (!text.contains('@')) {
      return 'The email must contain @';
    }
    return null;
  }

  /// A password must be at least six characters, which is also Firebase's minimum.
  static String? password(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Please enter a password';
    }
    if (text.length < 6) {
      return 'The password must be at least 6 characters';
    }
    return null;
  }

  /// The confirmation must match the password exactly.
  static String? confirmPassword(String? value, String password) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm the password';
    }
    if (value != password) {
      return 'The passwords do not match';
    }
    return null;
  }

  /// A profile needs a name.
  static String? name(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter a name';
    }
    return null;
  }

  /// The age must be a whole number between 1 and 120.
  static String? age(String? value) {
    final int? parsed = int.tryParse((value ?? '').trim());
    if (parsed == null) {
      return 'Please enter the age as a number';
    }
    if (parsed < 1 || parsed > 120) {
      return 'The age must be between 1 and 120';
    }
    return null;
  }

  /// A profile needs a hobby.
  static String? hobby(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Please enter a favourite hobby';
    }
    return null;
  }
}
