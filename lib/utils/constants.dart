// lib/utils/constants.dart
class Constants {
  // App-wide constants
  static const String appName = "JomLari";
  static const String adminUsername = "admin";
  static const String adminPassword = "@dm1n";
  //admin validations
  static bool isAdmin(String? username, String? password) {
    return username == adminUsername && password == adminPassword;
  }

  // Database table names
  static const String tableUsers = "users";
  static const String tableEvents = "events";
  static const String tableRegistrations = "registrations";

  // User statuses
  static const String userStatusActive = "active";
  static const String userStatusSuspended = "suspended";

  // Event statuses
  static const int eventActive = 1;
  static const int eventInactive = 0;

  // Regular expressions
  static const String emailRegex =
      r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}\$";
  static const String nricRegex = r"^\d{12}\$";

  // Error messages
  static const String errorInvalidEmail = "Enter a valid email address.";
  static const String errorInvalidPassword =
      "Password must be at least 6 characters.";
  static const String errorPasswordsDoNotMatch = "Passwords do not match.";
  static const String errorInvalidPhone = "Phone number must be 10-12 digits.";
  static const String errorInvalidNric = "NRIC must be exactly 12 digits.";

  // General messages
  static const String successRegistration = "Registration successful!";
  static const String loginFailed = "Invalid email or password.";
}
