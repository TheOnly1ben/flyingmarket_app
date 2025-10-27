import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecurityService {
  static const String _encryptionKeyKey = 'encryption_key';
  static const String _sessionTokenKey = 'session_token';
  static const String _lastActivityKey = 'last_activity';
  static const String _failedAttemptsKey = 'failed_attempts';
  static const String _lockoutUntilKey = 'lockout_until';
  static const String _securitySettingsKey = 'security_settings';

  final SharedPreferences _prefs;

  SecurityService(this._prefs);

  // Password and PIN security
  Future<String> hashPassword(String password) async {
    final salt = _generateSalt();
    final bytes = utf8.encode(password + salt);
    final digest = sha256.convert(bytes);

    // Store salt with hash (separated by :)
    return '$salt:${digest.toString()}';
  }

  Future<bool> verifyPassword(String password, String hashedPassword) async {
    try {
      final parts = hashedPassword.split(':');
      if (parts.length != 2) return false;

      final salt = parts[0];
      final hash = parts[1];

      final bytes = utf8.encode(password + salt);
      final digest = sha256.convert(bytes);

      return digest.toString() == hash;
    } catch (e) {
      developer.log('Error verifying password: $e');
      return false;
    }
  }

  String _generateSalt({int length = 32}) {
    final random = Random.secure();
    final chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    return String.fromCharCodes(
      Iterable.generate(
        length,
        (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  // Session management
  Future<String> createSession(String userId) async {
    final sessionToken = _generateSessionToken();

    await _prefs.setString(_sessionTokenKey, sessionToken);
    await _prefs.setString('session_user_id', userId);
    await _prefs.setInt(
      _lastActivityKey,
      DateTime.now().millisecondsSinceEpoch,
    );

    developer.log('Security: Created session for user $userId');
    return sessionToken;
  }

  Future<bool> validateSession() async {
    try {
      final sessionToken = _prefs.getString(_sessionTokenKey);
      final lastActivity = _prefs.getInt(_lastActivityKey);

      if (sessionToken == null || lastActivity == null) {
        return false;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final sessionDuration = now - lastActivity;

      // Session expires after 30 minutes of inactivity
      const maxInactivity = 30 * 60 * 1000; // 30 minutes in milliseconds

      if (sessionDuration > maxInactivity) {
        await invalidateSession();
        return false;
      }

      // Update last activity
      await _prefs.setInt(_lastActivityKey, now);
      return true;
    } catch (e) {
      developer.log('Error validating session: $e');
      return false;
    }
  }

  Future<void> invalidateSession() async {
    await _prefs.remove(_sessionTokenKey);
    await _prefs.remove('session_user_id');
    await _prefs.remove(_lastActivityKey);
    developer.log('Security: Session invalidated');
  }

  String _generateSessionToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  // Account lockout for failed login attempts
  Future<bool> checkAccountLockout() async {
    final lockoutUntil = _prefs.getInt(_lockoutUntilKey);
    if (lockoutUntil == null) return false;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (now < lockoutUntil) {
      final remainingTime = Duration(milliseconds: lockoutUntil - now);
      developer.log(
        'Account locked for ${remainingTime.inMinutes} more minutes',
      );
      return true;
    } else {
      // Lockout expired, clear it
      await _clearFailedAttempts();
      return false;
    }
  }

  Future<void> recordFailedLoginAttempt() async {
    final currentAttempts = _prefs.getInt(_failedAttemptsKey) ?? 0;
    final newAttempts = currentAttempts + 1;

    await _prefs.setInt(_failedAttemptsKey, newAttempts);

    // Lock account after 5 failed attempts
    if (newAttempts >= 5) {
      final lockoutDuration = Duration(
        minutes: 15 * newAttempts,
      ); // Exponential backoff
      final lockoutUntil = DateTime.now()
          .add(lockoutDuration)
          .millisecondsSinceEpoch;

      await _prefs.setInt(_lockoutUntilKey, lockoutUntil);
      developer.log('Account locked for ${lockoutDuration.inMinutes} minutes');
    }
  }

  Future<void> recordSuccessfulLogin() async {
    await _clearFailedAttempts();
  }

  Future<void> _clearFailedAttempts() async {
    await _prefs.remove(_failedAttemptsKey);
    await _prefs.remove(_lockoutUntilKey);
  }

  Future<int> getFailedAttempts() async {
    return _prefs.getInt(_failedAttemptsKey) ?? 0;
  }

  // Data encryption for sensitive information
  Future<String> encryptData(String data) async {
    try {
      // Simple XOR encryption for demonstration
      // In production, use proper encryption libraries
      final key = await _getOrCreateEncryptionKey();
      final encrypted = _xorEncrypt(data, key);
      return base64.encode(utf8.encode(encrypted));
    } catch (e) {
      developer.log('Error encrypting data: $e');
      rethrow;
    }
  }

  Future<String> decryptData(String encryptedData) async {
    try {
      final key = await _getOrCreateEncryptionKey();
      final decoded = utf8.decode(base64.decode(encryptedData));
      return _xorEncrypt(decoded, key);
    } catch (e) {
      developer.log('Error decrypting data: $e');
      rethrow;
    }
  }

  Future<String> _getOrCreateEncryptionKey() async {
    String? key = _prefs.getString(_encryptionKeyKey);
    if (key == null) {
      key = _generateSalt(length: 64);
      await _prefs.setString(_encryptionKeyKey, key);
    }
    return key;
  }

  String _xorEncrypt(String data, String key) {
    final result = StringBuffer();
    for (int i = 0; i < data.length; i++) {
      final dataChar = data.codeUnitAt(i);
      final keyChar = key.codeUnitAt(i % key.length);
      result.writeCharCode(dataChar ^ keyChar);
    }
    return result.toString();
  }

  // Security settings
  Future<void> saveSecuritySettings(SecuritySettings settings) async {
    await _prefs.setString(_securitySettingsKey, jsonEncode(settings.toJson()));
  }

  Future<SecuritySettings> getSecuritySettings() async {
    try {
      final settingsJson = _prefs.getString(_securitySettingsKey);
      if (settingsJson == null) {
        return SecuritySettings.defaultSettings();
      }

      final Map<String, dynamic> json = jsonDecode(settingsJson);
      return SecuritySettings.fromJson(json);
    } catch (e) {
      developer.log('Error getting security settings: $e');
      return SecuritySettings.defaultSettings();
    }
  }

  // Input validation and sanitization
  bool isValidEmail(String email) {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(email);
  }

  bool isValidPassword(String password) {
    // At least 8 characters, contains letters and numbers
    return password.length >= 8 &&
        RegExp(r'^(?=.*[A-Za-z])(?=.*\d)').hasMatch(password);
  }

  bool isValidPin(String pin) {
    return pin.length >= 4 && RegExp(r'^\d+$').hasMatch(pin);
  }

  String sanitizeInput(String input) {
    // Remove potentially dangerous characters
    return input
        .replaceAll(RegExp(r'[<>"%;()&+]'), '')
        .replaceAll("'", "")
        .trim();
  }

  // Audit logging for security events
  Future<void> logSecurityEvent(SecurityEvent event) async {
    final logEntry = SecurityLogEntry(
      event: event,
      timestamp: DateTime.now(),
      details: event.details,
    );

    await _saveSecurityLog(logEntry);
    developer.log('Security event logged: ${event.type}');
  }

  Future<void> _saveSecurityLog(SecurityLogEntry entry) async {
    try {
      final logs = await getSecurityLogs();
      logs.insert(0, entry);

      // Keep only last 1000 entries
      if (logs.length > 1000) {
        logs.removeRange(1000, logs.length);
      }

      final jsonLogs = logs.map((log) => log.toJson()).toList();
      await _prefs.setString('security_logs', jsonEncode(jsonLogs));
    } catch (e) {
      developer.log('Error saving security log: $e');
    }
  }

  Future<List<SecurityLogEntry>> getSecurityLogs() async {
    try {
      final logsJson = _prefs.getString('security_logs');
      if (logsJson == null) return [];

      final List<dynamic> jsonList = jsonDecode(logsJson);
      return jsonList.map((json) => SecurityLogEntry.fromJson(json)).toList();
    } catch (e) {
      developer.log('Error getting security logs: $e');
      return [];
    }
  }

  // Permission checking
  bool hasPermission(String userId, String permission) {
    // This would integrate with your user role system
    // For now, return true for demonstration
    return true;
  }

  List<String> getUserPermissions(String userId) {
    // This would return actual user permissions from your user system
    return [
      'read_sales',
      'write_sales',
      'read_products',
      'write_products',
      'read_stock',
      'write_stock',
      'admin_access',
    ];
  }
}

class SecuritySettings {
  final bool requirePin;
  final bool enableBiometric;
  final int sessionTimeout; // minutes
  final bool enableAuditLogging;
  final bool encryptSensitiveData;
  final int maxFailedAttempts;
  final int lockoutDuration; // minutes

  SecuritySettings({
    required this.requirePin,
    required this.enableBiometric,
    required this.sessionTimeout,
    required this.enableAuditLogging,
    required this.encryptSensitiveData,
    required this.maxFailedAttempts,
    required this.lockoutDuration,
  });

  factory SecuritySettings.defaultSettings() {
    return SecuritySettings(
      requirePin: true,
      enableBiometric: false,
      sessionTimeout: 30,
      enableAuditLogging: true,
      encryptSensitiveData: true,
      maxFailedAttempts: 5,
      lockoutDuration: 15,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'requirePin': requirePin,
      'enableBiometric': enableBiometric,
      'sessionTimeout': sessionTimeout,
      'enableAuditLogging': enableAuditLogging,
      'encryptSensitiveData': encryptSensitiveData,
      'maxFailedAttempts': maxFailedAttempts,
      'lockoutDuration': lockoutDuration,
    };
  }

  factory SecuritySettings.fromJson(Map<String, dynamic> json) {
    return SecuritySettings(
      requirePin: json['requirePin'] ?? true,
      enableBiometric: json['enableBiometric'] ?? false,
      sessionTimeout: json['sessionTimeout'] ?? 30,
      enableAuditLogging: json['enableAuditLogging'] ?? true,
      encryptSensitiveData: json['encryptSensitiveData'] ?? true,
      maxFailedAttempts: json['maxFailedAttempts'] ?? 5,
      lockoutDuration: json['lockoutDuration'] ?? 15,
    );
  }
}

class SecurityEvent {
  final SecurityEventType type;
  final String userId;
  final String details;
  final Map<String, dynamic> metadata;

  SecurityEvent({
    required this.type,
    required this.userId,
    required this.details,
    this.metadata = const {},
  });
}

enum SecurityEventType {
  login,
  logout,
  failedLogin,
  accountLocked,
  passwordChange,
  dataAccess,
  dataModification,
  permissionDenied,
  sessionExpired,
}

class SecurityLogEntry {
  final SecurityEvent event;
  final DateTime timestamp;
  final String details;

  SecurityLogEntry({
    required this.event,
    required this.timestamp,
    required this.details,
  });

  Map<String, dynamic> toJson() {
    return {
      'eventType': event.type.toString(),
      'userId': event.userId,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
      'metadata': event.metadata,
    };
  }

  factory SecurityLogEntry.fromJson(Map<String, dynamic> json) {
    return SecurityLogEntry(
      event: SecurityEvent(
        type: _parseEventType(json['eventType']),
        userId: json['userId'],
        details: json['details'],
        metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
      ),
      timestamp: DateTime.parse(json['timestamp']),
      details: json['details'],
    );
  }

  static SecurityEventType _parseEventType(String typeString) {
    return SecurityEventType.values.firstWhere(
      (type) => type.toString() == typeString,
      orElse: () => SecurityEventType.dataAccess,
    );
  }
}

// Role-based permissions
enum UserRole { admin, manager, cashier, viewer }

class PermissionManager {
  static const Map<UserRole, List<String>> _rolePermissions = {
    UserRole.admin: [
      'read_sales',
      'write_sales',
      'delete_sales',
      'read_products',
      'write_products',
      'delete_products',
      'read_stock',
      'write_stock',
      'read_shops',
      'write_shops',
      'delete_shops',
      'read_users',
      'write_users',
      'delete_users',
      'admin_access',
      'view_reports',
      'export_data',
    ],
    UserRole.manager: [
      'read_sales',
      'write_sales',
      'read_products',
      'write_products',
      'read_stock',
      'write_stock',
      'read_shops',
      'view_reports',
      'export_data',
    ],
    UserRole.cashier: [
      'read_sales',
      'write_sales',
      'read_products',
      'read_stock',
      'write_stock',
    ],
    UserRole.viewer: [
      'read_sales',
      'read_products',
      'read_stock',
      'view_reports',
    ],
  };

  static List<String> getPermissions(UserRole role) {
    return _rolePermissions[role] ?? [];
  }

  static bool hasPermission(UserRole role, String permission) {
    final permissions = getPermissions(role);
    return permissions.contains(permission);
  }

  static UserRole parseRole(String roleString) {
    return UserRole.values.firstWhere(
      (role) => role.toString().split('.').last == roleString,
      orElse: () => UserRole.viewer,
    );
  }
}
