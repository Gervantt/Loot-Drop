/// Input checks for things the user types.
library;

final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

/// Simple, permissive email check: something@something.tld, no spaces.
bool isValidEmail(String value) => value.length <= 254 && _email.hasMatch(value.trim());

/// For TextFormField.validator: null = OK, otherwise the error text.
/// An empty field is allowed and means "no alerts".
String? validateAlertEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty || isValidEmail(text)) return null;
  return 'Enter an email like name@example.com';
}
