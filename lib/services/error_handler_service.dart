import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ErrorHandlerService {
  static const String _errorLogsKey = 'error_logs';
  static const String _crashReportsKey = 'crash_reports';
  static const String _errorSettingsKey = 'error_settings';

  final SharedPreferences _prefs;

  ErrorHandlerService(this._prefs);

  // Global error handler setup
  static void setupGlobalErrorHandling() {
    // Handle Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleFlutterError(details);
    };

    // Handle platform errors (outside Flutter)
    PlatformDispatcher.instance.onError = (error, stack) {
      _handlePlatformError(error, stack);
      return true;
    };
  }

  static void _handleFlutterError(FlutterErrorDetails details) {
    final errorInfo = AppError(
      type: ErrorType.flutter,
      message: details.exception.toString(),
      stackTrace: details.stack.toString(),
      timestamp: DateTime.now(),
      context: details.context?.toString() ?? 'Unknown',
      library: details.library ?? 'Unknown',
      severity: _getSeverityFromError(details.exception),
    );

    developer.log(
      'Flutter Error: ${errorInfo.message}',
      error: details.exception,
      stackTrace: details.stack,
    );

    // In production, you would send this to a logging service
    _logError(errorInfo);
  }

  static bool _handlePlatformError(Object error, StackTrace stack) {
    final errorInfo = AppError(
      type: ErrorType.platform,
      message: error.toString(),
      stackTrace: stack.toString(),
      timestamp: DateTime.now(),
      context: 'Platform Error',
      severity: ErrorSeverity.high,
    );

    developer.log(
      'Platform Error: ${errorInfo.message}',
      error: error,
      stackTrace: stack,
    );

    _logError(errorInfo);
    return true;
  }

  static void _logError(AppError error) {
    // This would integrate with your error handler service instance
    developer.log('Error logged: ${error.type} - ${error.message}');
  }

  // Error logging
  Future<void> logError(AppError error) async {
    try {
      final errors = await getErrorLogs();
      errors.insert(0, error);

      // Keep only last 500 errors
      if (errors.length > 500) {
        errors.removeRange(500, errors.length);
      }

      final jsonErrors = errors.map((e) => e.toJson()).toList();
      await _prefs.setString(_errorLogsKey, jsonEncode(jsonErrors));

      developer.log('Error logged: ${error.type} - ${error.message}');

      // Send to analytics/reporting service in production
      await _sendErrorReport(error);
    } catch (e) {
      developer.log('Failed to log error: $e');
    }
  }

  Future<List<AppError>> getErrorLogs() async {
    try {
      final errorsJson = _prefs.getString(_errorLogsKey);
      if (errorsJson == null) return [];

      final List<dynamic> jsonList = jsonDecode(errorsJson);
      return jsonList.map((json) => AppError.fromJson(json)).toList();
    } catch (e) {
      developer.log('Failed to get error logs: $e');
      return [];
    }
  }

  Future<void> clearErrorLogs() async {
    await _prefs.remove(_errorLogsKey);
  }

  // User-friendly error handling
  void handleUserError(
    BuildContext context,
    dynamic error, {
    String? customMessage,
    bool showSnackBar = true,
    VoidCallback? onRetry,
  }) {
    final userMessage = _getUserFriendlyMessage(error, customMessage);

    if (showSnackBar) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userMessage),
          backgroundColor: _getErrorColor(error),
          action: onRetry != null
              ? SnackBarAction(label: 'Retry', onPressed: onRetry)
              : null,
        ),
      );
    }

    // Log the error
    final appError = AppError(
      type: ErrorType.user,
      message: error.toString(),
      stackTrace: StackTrace.current.toString(),
      timestamp: DateTime.now(),
      context: 'User Action',
      userMessage: userMessage,
      severity: _getSeverityFromError(error),
    );

    logError(appError);
  }

  String _getUserFriendlyMessage(dynamic error, String? customMessage) {
    if (customMessage != null) return customMessage;

    if (error is NetworkException) {
      return 'Network connection problem. Please check your internet connection.';
    } else if (error is ValidationException) {
      return error.message;
    } else if (error is StorageException) {
      return 'Unable to save data. Please try again.';
    } else if (error is AuthenticationException) {
      return 'Authentication failed. Please login again.';
    } else if (error is PermissionException) {
      return 'You don\'t have permission to perform this action.';
    } else if (error is SocketException) {
      return 'Network connection failed. Please check your internet connection.';
    } else if (error is FormatException) {
      return 'Invalid data format. Please try again.';
    } else if (error is TimeoutException) {
      return 'Operation timed out. Please try again.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Color _getErrorColor(dynamic error) {
    final severity = _getSeverityFromError(error);
    switch (severity) {
      case ErrorSeverity.low:
        return Colors.blue;
      case ErrorSeverity.medium:
        return Colors.orange;
      case ErrorSeverity.high:
        return Colors.red;
      case ErrorSeverity.critical:
        return Colors.red.shade900;
    }
  }

  static ErrorSeverity _getSeverityFromError(dynamic error) {
    if (error is AuthenticationException || error is PermissionException) {
      return ErrorSeverity.high;
    } else if (error is NetworkException || error is StorageException) {
      return ErrorSeverity.medium;
    } else if (error is ValidationException) {
      return ErrorSeverity.low;
    } else if (error.toString().contains('critical') ||
        error.toString().contains('fatal')) {
      return ErrorSeverity.critical;
    } else {
      return ErrorSeverity.medium;
    }
  }

  // Network error handling
  Future<T> handleNetworkCall<T>(Future<T> Function() networkCall) async {
    try {
      return await networkCall();
    } on SocketException {
      throw NetworkException('No internet connection available');
    } on HttpException catch (e) {
      throw NetworkException('HTTP error: ${e.message}');
    } on FormatException {
      throw NetworkException('Invalid response format from server');
    } catch (e) {
      throw NetworkException('Network error: $e');
    }
  }

  // Storage error handling
  Future<T> handleStorageOperation<T>(Future<T> Function() storageCall) async {
    try {
      return await storageCall();
    } on FileSystemException catch (e) {
      throw StorageException('File system error: ${e.message}');
    } catch (e) {
      throw StorageException('Storage error: $e');
    }
  }

  // Validation error handling
  void validateInput(
    String input,
    String fieldName, {
    int? minLength,
    int? maxLength,
    RegExp? pattern,
    bool required = false,
  }) {
    if (required && input.trim().isEmpty) {
      throw ValidationException('$fieldName is required');
    }

    if (minLength != null && input.length < minLength) {
      throw ValidationException(
        '$fieldName must be at least $minLength characters',
      );
    }

    if (maxLength != null && input.length > maxLength) {
      throw ValidationException(
        '$fieldName must be no more than $maxLength characters',
      );
    }

    if (pattern != null && !pattern.hasMatch(input)) {
      throw ValidationException('$fieldName format is invalid');
    }
  }

  // Crash reporting
  Future<void> reportCrash(CrashReport crash) async {
    try {
      final crashes = await getCrashReports();
      crashes.insert(0, crash);

      // Keep only last 50 crash reports
      if (crashes.length > 50) {
        crashes.removeRange(50, crashes.length);
      }

      final jsonCrashes = crashes.map((c) => c.toJson()).toList();
      await _prefs.setString(_crashReportsKey, jsonEncode(jsonCrashes));

      developer.log('Crash reported: ${crash.error}');
    } catch (e) {
      developer.log('Failed to report crash: $e');
    }
  }

  Future<List<CrashReport>> getCrashReports() async {
    try {
      final crashesJson = _prefs.getString(_crashReportsKey);
      if (crashesJson == null) return [];

      final List<dynamic> jsonList = jsonDecode(crashesJson);
      return jsonList.map((json) => CrashReport.fromJson(json)).toList();
    } catch (e) {
      developer.log('Failed to get crash reports: $e');
      return [];
    }
  }

  // Error analytics
  Future<ErrorAnalytics> getErrorAnalytics() async {
    final errors = await getErrorLogs();
    final crashes = await getCrashReports();

    final now = DateTime.now();
    final last24Hours = now.subtract(const Duration(hours: 24));
    final last7Days = now.subtract(const Duration(days: 7));

    final errorsLast24h = errors
        .where((e) => e.timestamp.isAfter(last24Hours))
        .length;
    final errorsLast7d = errors
        .where((e) => e.timestamp.isAfter(last7Days))
        .length;
    final crashesLast24h = crashes
        .where((c) => c.timestamp.isAfter(last24Hours))
        .length;
    final crashesLast7d = crashes
        .where((c) => c.timestamp.isAfter(last7Days))
        .length;

    final errorsByType = <ErrorType, int>{};
    for (final error in errors) {
      errorsByType[error.type] = (errorsByType[error.type] ?? 0) + 1;
    }

    final errorsBySeverity = <ErrorSeverity, int>{};
    for (final error in errors) {
      errorsBySeverity[error.severity] =
          (errorsBySeverity[error.severity] ?? 0) + 1;
    }

    return ErrorAnalytics(
      totalErrors: errors.length,
      totalCrashes: crashes.length,
      errorsLast24Hours: errorsLast24h,
      errorsLast7Days: errorsLast7d,
      crashesLast24Hours: crashesLast24h,
      crashesLast7Days: crashesLast7d,
      errorsByType: errorsByType,
      errorsBySeverity: errorsBySeverity,
    );
  }

  // Send error report to external service
  Future<void> _sendErrorReport(AppError error) async {
    try {
      // In production, this would send to services like:
      // - Crashlytics
      // - Sentry
      // - Custom logging service

      developer.log('Would send error report: ${error.message}');

      // Example implementation:
      // await http.post(
      //   Uri.parse('https://your-logging-service.com/errors'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode(error.toJson()),
      // );
    } catch (e) {
      developer.log('Failed to send error report: $e');
    }
  }

  // Error handler settings
  Future<void> saveErrorSettings(ErrorSettings settings) async {
    await _prefs.setString(_errorSettingsKey, jsonEncode(settings.toJson()));
  }

  Future<ErrorSettings> getErrorSettings() async {
    try {
      final settingsJson = _prefs.getString(_errorSettingsKey);
      if (settingsJson == null) {
        return ErrorSettings.defaultSettings();
      }

      final Map<String, dynamic> json = jsonDecode(settingsJson);
      return ErrorSettings.fromJson(json);
    } catch (e) {
      developer.log('Failed to get error settings: $e');
      return ErrorSettings.defaultSettings();
    }
  }
}

// Custom exception classes
class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}

class StorageException implements Exception {
  final String message;
  StorageException(this.message);

  @override
  String toString() => 'StorageException: $message';
}

class ValidationException implements Exception {
  final String message;
  ValidationException(this.message);

  @override
  String toString() => 'ValidationException: $message';
}

class AuthenticationException implements Exception {
  final String message;
  AuthenticationException(this.message);

  @override
  String toString() => 'AuthenticationException: $message';
}

class PermissionException implements Exception {
  final String message;
  PermissionException(this.message);

  @override
  String toString() => 'PermissionException: $message';
}

class TimeoutException implements Exception {
  final String message;
  TimeoutException(this.message);

  @override
  String toString() => 'TimeoutException: $message';
}

// Error models
class AppError {
  final ErrorType type;
  final String message;
  final String stackTrace;
  final DateTime timestamp;
  final String context;
  final String? library;
  final String? userMessage;
  final ErrorSeverity severity;
  final Map<String, dynamic> metadata;

  AppError({
    required this.type,
    required this.message,
    required this.stackTrace,
    required this.timestamp,
    required this.context,
    this.library,
    this.userMessage,
    required this.severity,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.toString(),
      'message': message,
      'stackTrace': stackTrace,
      'timestamp': timestamp.toIso8601String(),
      'context': context,
      'library': library,
      'userMessage': userMessage,
      'severity': severity.toString(),
      'metadata': metadata,
    };
  }

  factory AppError.fromJson(Map<String, dynamic> json) {
    return AppError(
      type: _parseErrorType(json['type']),
      message: json['message'],
      stackTrace: json['stackTrace'],
      timestamp: DateTime.parse(json['timestamp']),
      context: json['context'],
      library: json['library'],
      userMessage: json['userMessage'],
      severity: _parseErrorSeverity(json['severity']),
      metadata: Map<String, dynamic>.from(json['metadata'] ?? {}),
    );
  }

  static ErrorType _parseErrorType(String typeString) {
    return ErrorType.values.firstWhere(
      (type) => type.toString() == typeString,
      orElse: () => ErrorType.unknown,
    );
  }

  static ErrorSeverity _parseErrorSeverity(String severityString) {
    return ErrorSeverity.values.firstWhere(
      (severity) => severity.toString() == severityString,
      orElse: () => ErrorSeverity.medium,
    );
  }
}

enum ErrorType {
  flutter,
  platform,
  network,
  storage,
  validation,
  authentication,
  permission,
  timeout,
  user,
  unknown,
}

enum ErrorSeverity { low, medium, high, critical }

class CrashReport {
  final String error;
  final String stackTrace;
  final DateTime timestamp;
  final String appVersion;
  final String platform;
  final Map<String, dynamic> deviceInfo;

  CrashReport({
    required this.error,
    required this.stackTrace,
    required this.timestamp,
    required this.appVersion,
    required this.platform,
    this.deviceInfo = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'error': error,
      'stackTrace': stackTrace,
      'timestamp': timestamp.toIso8601String(),
      'appVersion': appVersion,
      'platform': platform,
      'deviceInfo': deviceInfo,
    };
  }

  factory CrashReport.fromJson(Map<String, dynamic> json) {
    return CrashReport(
      error: json['error'],
      stackTrace: json['stackTrace'],
      timestamp: DateTime.parse(json['timestamp']),
      appVersion: json['appVersion'],
      platform: json['platform'],
      deviceInfo: Map<String, dynamic>.from(json['deviceInfo'] ?? {}),
    );
  }
}

class ErrorAnalytics {
  final int totalErrors;
  final int totalCrashes;
  final int errorsLast24Hours;
  final int errorsLast7Days;
  final int crashesLast24Hours;
  final int crashesLast7Days;
  final Map<ErrorType, int> errorsByType;
  final Map<ErrorSeverity, int> errorsBySeverity;

  ErrorAnalytics({
    required this.totalErrors,
    required this.totalCrashes,
    required this.errorsLast24Hours,
    required this.errorsLast7Days,
    required this.crashesLast24Hours,
    required this.crashesLast7Days,
    required this.errorsByType,
    required this.errorsBySeverity,
  });
}

class ErrorSettings {
  final bool enableErrorLogging;
  final bool enableCrashReporting;
  final bool sendErrorReports;
  final bool showUserFriendlyErrors;
  final ErrorSeverity minimumLogLevel;
  final int maxErrorLogs;
  final int maxCrashReports;

  ErrorSettings({
    required this.enableErrorLogging,
    required this.enableCrashReporting,
    required this.sendErrorReports,
    required this.showUserFriendlyErrors,
    required this.minimumLogLevel,
    required this.maxErrorLogs,
    required this.maxCrashReports,
  });

  factory ErrorSettings.defaultSettings() {
    return ErrorSettings(
      enableErrorLogging: true,
      enableCrashReporting: true,
      sendErrorReports: false, // Disabled by default for privacy
      showUserFriendlyErrors: true,
      minimumLogLevel: ErrorSeverity.low,
      maxErrorLogs: 500,
      maxCrashReports: 50,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enableErrorLogging': enableErrorLogging,
      'enableCrashReporting': enableCrashReporting,
      'sendErrorReports': sendErrorReports,
      'showUserFriendlyErrors': showUserFriendlyErrors,
      'minimumLogLevel': minimumLogLevel.toString(),
      'maxErrorLogs': maxErrorLogs,
      'maxCrashReports': maxCrashReports,
    };
  }

  factory ErrorSettings.fromJson(Map<String, dynamic> json) {
    return ErrorSettings(
      enableErrorLogging: json['enableErrorLogging'] ?? true,
      enableCrashReporting: json['enableCrashReporting'] ?? true,
      sendErrorReports: json['sendErrorReports'] ?? false,
      showUserFriendlyErrors: json['showUserFriendlyErrors'] ?? true,
      minimumLogLevel: AppError._parseErrorSeverity(
        json['minimumLogLevel'] ?? ErrorSeverity.low.toString(),
      ),
      maxErrorLogs: json['maxErrorLogs'] ?? 500,
      maxCrashReports: json['maxCrashReports'] ?? 50,
    );
  }
}
