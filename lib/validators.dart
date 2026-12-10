// Plain validation functions for the Hotel Reservation App.
// Each function returns null when the value is valid, or an error message.

String? validateName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Please enter your name';
  if (name.length < 3) return 'Name must have at least 3 characters';
  return null;
}

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Please enter your email';
  final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!pattern.hasMatch(email)) return 'Enter a valid email address';
  return null;
}

String? validatePassword(String? value) {
  final pass = value?.trim() ?? '';
  if (pass.isEmpty) return 'Please enter your password';
  if (pass.length < 6) return 'Password must have at least 6 characters';
  return null;
}

String? validateConfirmPassword(String? value, String password) {
  final confirm = value?.trim() ?? '';
  if (confirm.isEmpty) return 'Please confirm your password';
  if (confirm != password.trim()) return 'Passwords do not match';
  return null;
}

String? validatePhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Please enter your phone number';
  if (!RegExp(r'^\d{10,11}$').hasMatch(phone)) {
    return 'Use 10 or 11 digits, numbers only';
  }
  return null;
}

String? validateCheckIn(DateTime? date) {
  if (date == null) return 'Choose a check-in date';
  return null;
}

String? validateAgreement(bool accepted) {
  if (!accepted) return 'Please accept the hotel policy';
  return null;
}
