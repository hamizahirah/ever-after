// lib/utils/validators.dart
class Validators {
  static String? validateRequired(String? value, String field) {
    if (value == null || value.isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.length < 10 || value.length > 12) {
      return 'Phone number must be 10-12 digits.';
    }
    return null;
  }

  static String? validateNric(String? value) {
    if (value == null ||
        value.length != 12 ||
        !RegExp(r'^\d{12}\$').hasMatch(value)) {
      return 'NRIC must be exactly 12 digits.';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null ||
        !RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}")
            .hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null ||
        value.length < 6 ||
        value.length > 12 ||
        !RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d]{6,12}\$').hasMatch(value)) {
      return 'Password must be 6-12 characters with letters and numbers.';
    }
    return null;
  }

  static String? validateConfirmPassword(
      String? value, String originalPassword) {
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }
}
