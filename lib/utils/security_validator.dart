import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class SecurityValidator {
  // Email validation
  static bool isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  // Phone number validation (basic)
  static bool isValidPhoneNumber(String phone) {
    return RegExp(
      r'^\+?[1-9]\d{1,14}$',
    ).hasMatch(phone.replaceAll(RegExp(r'[^\d+]'), ''));
  }

  // Password strength validation
  static PasswordStrength getPasswordStrength(String password) {
    if (password.length < 6) return PasswordStrength.weak;

    int score = 0;

    // Length check
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;

    // Character variety checks
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) score++;

    if (score < 3) return PasswordStrength.weak;
    if (score < 5) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  // Input sanitization
  static String sanitizeInput(String input) {
    return input
        .replaceAll(RegExp(r'[<>]'), '')
        .replaceAll(RegExp(r'[&"]'), '')
        .trim();
  }

  // SQL injection prevention (for raw queries if needed)
  static String escapeSqlString(String input) {
    return input.replaceAll("'", "''");
  }

  // Generate secure random string
  static String generateSecureRandomString(int length) {
    const chars =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random rnd = Random.secure();
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
      ),
    );
  }

  // Hash sensitive data
  static String hashData(String data) {
    var bytes = utf8.encode(data);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Validate price input
  static bool isValidPrice(String price) {
    return RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(price);
  }

  // Validate quantity input
  static bool isValidQuantity(String quantity) {
    return RegExp(r'^\d+$').hasMatch(quantity) && int.parse(quantity) > 0;
  }

  // Validate business registration number
  static bool isValidBusinessRegistration(String regNumber) {
    return regNumber.length >= 6 && RegExp(r'^[A-Z0-9]+$').hasMatch(regNumber);
  }

  // Check for suspicious patterns
  static bool containsSuspiciousPatterns(String input) {
    final suspiciousPatterns = [
      RegExp(r'<script', caseSensitive: false),
      RegExp(r'javascript:', caseSensitive: false),
      RegExp(r'on\w+\s*=', caseSensitive: false),
      RegExp(r'eval\s*\(', caseSensitive: false),
      RegExp(r'union\s+select', caseSensitive: false),
      RegExp(r'drop\s+table', caseSensitive: false),
    ];

    return suspiciousPatterns.any((pattern) => pattern.hasMatch(input));
  }

  // Validate file upload
  static bool isValidFileType(String filename, List<String> allowedExtensions) {
    String extension = filename.split('.').last.toLowerCase();
    return allowedExtensions.contains(extension);
  }

  // Validate file size (in bytes)
  static bool isValidFileSize(int fileSize, int maxSizeInMB) {
    return fileSize <= maxSizeInMB * 1024 * 1024;
  }

  // Rate limiting check (simple in-memory implementation)
  static final Map<String, List<DateTime>> _requestHistory = {};

  static bool isRateLimited(
    String identifier,
    int maxRequests,
    Duration timeWindow,
  ) {
    final now = DateTime.now();
    final windowStart = now.subtract(timeWindow);

    _requestHistory[identifier] ??= [];
    _requestHistory[identifier]!.removeWhere(
      (time) => time.isBefore(windowStart),
    );

    if (_requestHistory[identifier]!.length >= maxRequests) {
      return true;
    }

    _requestHistory[identifier]!.add(now);
    return false;
  }

  // Clean up old rate limiting data
  static void cleanupRateLimitData() {
    final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
    _requestHistory.removeWhere((key, requests) {
      requests.removeWhere((time) => time.isBefore(oneHourAgo));
      return requests.isEmpty;
    });
  }
}

enum PasswordStrength { weak, medium, strong }

class FormValidator {
  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    if (!SecurityValidator.isValidEmail(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  // Phone validation
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }
    if (!SecurityValidator.isValidPhoneNumber(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    final strength = SecurityValidator.getPasswordStrength(value);
    if (strength == PasswordStrength.weak) {
      return 'Password is too weak. Use a mix of letters, numbers, and symbols';
    }

    return null;
  }

  // Confirm password validation
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Price validation
  static String? validatePrice(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Price is required';
    }
    if (!SecurityValidator.isValidPrice(value)) {
      return 'Please enter a valid price (e.g., 10.99)';
    }
    final price = double.tryParse(value);
    if (price == null || price <= 0) {
      return 'Price must be greater than 0';
    }
    return null;
  }

  // Quantity validation
  static String? validateQuantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Quantity is required';
    }
    if (!SecurityValidator.isValidQuantity(value)) {
      return 'Please enter a valid quantity';
    }
    return null;
  }

  // Name validation
  static String? validateName(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    if (value.trim().length < 2) {
      return '$fieldName must be at least 2 characters';
    }
    if (SecurityValidator.containsSuspiciousPatterns(value)) {
      return '$fieldName contains invalid characters';
    }
    return null;
  }

  // Description validation
  static String? validateDescription(
    String? value, {
    bool required = false,
    int maxLength = 500,
  }) {
    if (required && (value == null || value.trim().isEmpty)) {
      return 'Description is required';
    }
    if (value != null && value.length > maxLength) {
      return 'Description must be less than $maxLength characters';
    }
    if (value != null && SecurityValidator.containsSuspiciousPatterns(value)) {
      return 'Description contains invalid characters';
    }
    return null;
  }

  // URL validation
  static String? validateUrl(String? value, {bool required = false}) {
    if (required && (value == null || value.trim().isEmpty)) {
      return 'URL is required';
    }
    if (value != null && value.isNotEmpty) {
      if (!RegExp(r'^https?:\/\/').hasMatch(value)) {
        return 'URL must start with http:// or https://';
      }
    }
    return null;
  }

  // Minimum length validation
  static String? validateMinLength(
    String? value,
    int minLength,
    String fieldName,
  ) {
    if (value == null || value.length < minLength) {
      return '$fieldName must be at least $minLength characters';
    }
    return null;
  }

  // Maximum length validation
  static String? validateMaxLength(
    String? value,
    int maxLength,
    String fieldName,
  ) {
    if (value != null && value.length > maxLength) {
      return '$fieldName must be less than $maxLength characters';
    }
    return null;
  }

  // Numeric validation
  static String? validateNumeric(
    String? value,
    String fieldName, {
    double? min,
    double? max,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    final number = double.tryParse(value);
    if (number == null) {
      return '$fieldName must be a valid number';
    }

    if (min != null && number < min) {
      return '$fieldName must be at least $min';
    }

    if (max != null && number > max) {
      return '$fieldName must be at most $max';
    }

    return null;
  }
}

class PermissionManager {
  // User roles
  static const String adminRole = 'admin';
  static const String managerRole = 'manager';
  static const String employeeRole = 'employee';
  static const String customerRole = 'customer';

  // Check if user has required role
  static bool hasRole(String userRole, String requiredRole) {
    switch (requiredRole) {
      case adminRole:
        return userRole == adminRole;
      case managerRole:
        return userRole == adminRole || userRole == managerRole;
      case employeeRole:
        return userRole == adminRole ||
            userRole == managerRole ||
            userRole == employeeRole;
      case customerRole:
        return true; // All authenticated users are at least customers
      default:
        return false;
    }
  }

  // Check specific permissions
  static bool canViewAnalytics(String userRole) {
    return hasRole(userRole, managerRole);
  }

  static bool canManageInventory(String userRole) {
    return hasRole(userRole, employeeRole);
  }

  static bool canManageUsers(String userRole) {
    return hasRole(userRole, adminRole);
  }

  static bool canViewCustomerData(String userRole) {
    return hasRole(userRole, employeeRole);
  }

  static bool canProcessOrders(String userRole) {
    return hasRole(userRole, employeeRole);
  }

  static bool canAccessSettings(String userRole) {
    return hasRole(userRole, managerRole);
  }
}
