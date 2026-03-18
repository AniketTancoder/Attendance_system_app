import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Log levels for filtering
enum LogLevel { debug, info, warning, error }

/// Extension to get display properties for LogLevel
extension LogLevelExtension on LogLevel {
  String get name {
    switch (this) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARNING';
      case LogLevel.error:
        return 'ERROR';
    }
  }

  Color get color {
    switch (this) {
      case LogLevel.debug:
        return Colors.grey;
      case LogLevel.info:
        return Colors.blue;
      case LogLevel.warning:
        return Colors.orange;
      case LogLevel.error:
        return Colors.red;
    }
  }

  int get priority {
    switch (this) {
      case LogLevel.debug:
        return 0;
      case LogLevel.info:
        return 1;
      case LogLevel.warning:
        return 2;
      case LogLevel.error:
        return 3;
    }
  }
}

/// App Logger - Centralized logging service
/// Provides structured logging with different levels and filtering
class AppLogger {
  AppLogger._();

  static AppLogger? _instance;
  static AppLogger get instance {
    _instance ??= AppLogger._();
    return _instance!;
  }

  /// Current minimum log level (logs below this level are ignored)
  LogLevel _minimumLevel = kDebugMode ? LogLevel.debug : LogLevel.info;

  /// Enable/disable logging entirely
  bool _enabled = true;

  /// Enable/disable logging to console
  bool _logToConsole = true;

  /// Enable/disable Android logcat output
  bool _logToAndroid = true;

  /// Log source names for different parts of the app
  static const String sourceMain = 'Main';
  static const String sourceNavigation = 'Navigation';
  static const String sourceAttendance = 'Attendance';
  static const String sourceFaceRecognition = 'FaceRecognition';
  static const String sourceFingerprint = 'Fingerprint';
  static const String sourceStorage = 'Storage';
  static const String sourceKioskMode = 'KioskMode';
  static const String sourceServices = 'Services';
  static const String sourceScreens = 'Screens';
  static const String sourceWidgets = 'Widgets';

  /// Get/set minimum log level
  LogLevel get minimumLevel => _minimumLevel;
  set minimumLevel(LogLevel level) => _minimumLevel = level;

  /// Enable/disable logging
  bool get enabled => _enabled;
  set enabled(bool value) => _enabled = value;

  /// Get/set console logging
  bool get logToConsole => _logToConsole;
  set logToConsole(bool value) => _logToConsole = value;

  /// Get/set Android logcat logging
  bool get logToAndroid => _logToAndroid;
  set logToAndroid(bool value) => _logToAndroid = value;

  /// Log a debug message
  void debug(String message, {String? source, Object? data}) {
    _log(LogLevel.debug, message, source: source, data: data);
  }

  /// Log an info message
  void info(String message, {String? source, Object? data}) {
    _log(LogLevel.info, message, source: source, data: data);
  }

  /// Log a warning message
  void warning(String message, {String? source, Object? data}) {
    _log(LogLevel.warning, message, source: source, data: data);
  }

  /// Log an error message
  void logError(
    String message, {
    String? source,
    Object? errorData,
    StackTrace? stackTrace,
  }) {
    _log(LogLevel.error, message, source: source, data: errorData);
    if (stackTrace != null) {
      _log(LogLevel.error, 'StackTrace: $stackTrace', source: source);
    }
  }

  /// Log with timing - useful for performance tracking
  void logWithTime(String message, DateTime startTime, {String? source}) {
    final duration = DateTime.now().difference(startTime);
    _log(
      LogLevel.info,
      '$message (took ${duration.inMilliseconds}ms)',
      source: source,
    );
  }

  /// Core logging method
  void _log(LogLevel level, String message, {String? source, Object? data}) {
    if (!_enabled || level.priority < _minimumLevel.priority) {
      return;
    }

    final timestamp = DateTime.now().toIso8601String();
    final sourceStr = source != null ? '[$source] ' : '';
    final dataStr = data != null ? ' | Data: $data' : '';
    final formattedMessage =
        '$timestamp ${level.name} $sourceStr$message$dataStr';

    // Log to Flutter console
    if (_logToConsole) {
      switch (level) {
        case LogLevel.debug:
          debugPrint(formattedMessage);
          break;
        case LogLevel.info:
          debugPrint(formattedMessage);
          break;
        case LogLevel.warning:
          debugPrint('\x1B[33m$formattedMessage\x1B[0m'); // Yellow
          break;
        case LogLevel.error:
          debugPrint('\x1B[31m$formattedMessage\x1B[0m'); // Red
          break;
      }
    }

    // Log to Android logcat with appropriate tag
    if (_logToAndroid && kDebugMode) {
      _logToAndroidLogcat(level, message, source);
    }
  }

  /// Log to Android logcat
  void _logToAndroidLogcat(LogLevel level, String message, String? source) {
    final tag = source != null ? 'ASDR_$source' : 'ASDR_App';
    final method = switch (level) {
      LogLevel.debug => SystemLogs.debug,
      LogLevel.info => SystemLogs.info,
      LogLevel.warning => SystemLogs.warning,
      LogLevel.error => SystemLogs.error,
    };
    method(tag, message);
  }

  /// Initialize logging with custom settings
  void initialize({
    LogLevel? minimumLevel,
    bool? enabled,
    bool? logToConsole,
    bool? logToAndroid,
  }) {
    if (minimumLevel != null) _minimumLevel = minimumLevel;
    if (enabled != null) _enabled = enabled;
    if (logToConsole != null) _logToConsole = logToConsole;
    if (logToAndroid != null) _logToAndroid = logToAndroid;

    info(
      'AppLogger initialized',
      source: sourceMain,
      data: {
        'minimumLevel': _minimumLevel.name,
        'enabled': _enabled,
        'logToConsole': _logToConsole,
        'logToAndroid': _logToAndroid,
      },
    );
  }

  /// Log app lifecycle events
  void logLifecycleEvent(String event, {String? screen}) {
    info(
      'App lifecycle: $event',
      source: sourceMain,
      data: screen != null ? {'screen': screen} : null,
    );
  }

  /// Log navigation events
  void logNavigation(String from, String to, {Map<String, dynamic>? args}) {
    info('Navigation: $from -> $to', source: sourceNavigation, data: args);
  }

  /// Log service initialization
  void logServiceInit(String serviceName, bool success, {Object? errorData}) {
    if (success) {
      info('Service initialized: $serviceName', source: sourceServices);
    } else {
      logError(
        'Service initialization failed: $serviceName',
        source: sourceServices,
        errorData: errorData,
      );
    }
  }

  /// Log attendance event
  void logAttendance(
    String employeeId,
    String eventType, {
    bool? success,
    String? message,
  }) {
    info(
      'Attendance $eventType: $employeeId',
      source: sourceAttendance,
      data: {'success': success, 'message': message},
    );
  }

  /// Log biometric operation
  void logBiometric(
    String operation,
    String employeeId,
    bool success, {
    String? details,
  }) {
    final level = success ? LogLevel.info : LogLevel.warning;
    final message =
        'Biometric $operation: $employeeId - ${success ? "SUCCESS" : "FAILED"}';
    _log(
      level,
      message,
      source: operation == 'FaceScan'
          ? sourceFaceRecognition
          : sourceFingerprint,
      data: details,
    );
  }
}

/// System-level logging methods for platform channels
class SystemLogs {
  SystemLogs._();

  static void debug(String tag, String message) {
    _log('D', tag, message);
  }

  static void info(String tag, String message) {
    _log('I', tag, message);
  }

  static void warning(String tag, String message) {
    _log('W', tag, message);
  }

  static void error(String tag, String message) {
    _log('E', tag, message);
  }

  static void _log(String level, String tag, String message) {
    // Use platform channel to log to Android logcat
    // This helps filter logs in logcat with tag
    if (kDebugMode) {
      // In debug mode, we can use debugPrint which already goes to logcat
      // For more control, we could use method channels
      debugPrint('$level/$tag: $message');
    }
  }
}
