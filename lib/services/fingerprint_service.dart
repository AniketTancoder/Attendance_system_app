import 'dart:math';
import 'package:flutter/services.dart';
import '../models/employee.dart';
import '../utils/app_constants.dart';
import 'logger_service.dart';

/// Fingerprint Service
/// Provides fingerprint scanner SDK integration structure
/// Uses platform channels to communicate with Android native code
class FingerprintService {
  static FingerprintService? _instance;
  static const MethodChannel _channel = MethodChannel(
    'com.asdr.attendance/fingerprint',
  );

  bool _isInitialized = false;
  final Random _random = Random();

  FingerprintService._();

  static FingerprintService get instance {
    _instance ??= FingerprintService._();
    return _instance!;
  }

  /// Initialize the fingerprint scanner
  /// Returns true if initialization successful
  Future<bool> initializeScanner() async {
    AppLogger.instance.info(
      'Initializing FingerprintService...',
      source: AppLogger.sourceFingerprint,
    );

    if (_isInitialized) {
      AppLogger.instance.debug(
        'Fingerprint scanner already initialized',
        source: AppLogger.sourceFingerprint,
      );
      return true;
    }

    try {
      // Try to initialize via platform channel (Android native)
      final result = await _channel.invokeMethod<bool>('initializeScanner');
      _isInitialized = result ?? false;

      AppLogger.instance.info(
        'Fingerprint scanner initialized via platform channel: $_isInitialized',
        source: AppLogger.sourceFingerprint,
      );

      return _isInitialized;
    } on PlatformException catch (e) {
      // Platform channel not available - use simulation mode
      AppLogger.instance.warning(
        'Platform channel not available, using simulation mode: ${e.message}',
        source: AppLogger.sourceFingerprint,
      );
      _isInitialized = true;
      return true;
    } catch (e) {
      // Fallback to simulation mode
      AppLogger.instance.warning(
        'Fingerprint scanner initialization failed, using simulation mode: $e',
        source: AppLogger.sourceFingerprint,
      );
      _isInitialized = true;
      return true;
    }
  }

  /// Check if fingerprint scanner is available
  Future<bool> isScannerAvailable() async {
    try {
      final result = await _channel.invokeMethod<bool>('isScannerAvailable');
      return result ?? false;
    } on PlatformException {
      // Simulate scanner availability
      return true;
    } catch (e) {
      return true;
    }
  }

  /// Capture fingerprint from scanner
  /// Returns fingerprint template as string
  Future<String?> captureFingerprint() async {
    AppLogger.instance.debug(
      'Capturing fingerprint...',
      source: AppLogger.sourceFingerprint,
    );

    if (!_isInitialized) {
      await initializeScanner();
    }

    try {
      // Try native capture
      final result = await _channel.invokeMethod<String>('captureFingerprint');

      AppLogger.instance.debug(
        'Fingerprint captured via platform channel',
        source: AppLogger.sourceFingerprint,
      );

      return result;
    } on PlatformException {
      // Simulate fingerprint capture for demo
      return _simulateFingerprintCapture();
    } catch (e) {
      return _simulateFingerprintCapture();
    }
  }

  /// Match captured fingerprint against stored template
  /// Returns similarity score between 0.0 and 1.0
  Future<double> matchFingerprint({
    required String capturedTemplate,
    required String storedTemplate,
  }) async {
    if (!_isInitialized) {
      await initializeScanner();
    }

    try {
      // Try native matching
      final result = await _channel.invokeMethod<double>('matchFingerprint', {
        'captured': capturedTemplate,
        'stored': storedTemplate,
      });
      return result ?? 0.0;
    } on PlatformException {
      // Simulate fingerprint matching
      return _simulateFingerprintMatch(capturedTemplate, storedTemplate);
    } catch (e) {
      return _simulateFingerprintMatch(capturedTemplate, storedTemplate);
    }
  }

  /// Simulate fingerprint verification for employee
  Future<FingerprintVerificationResult> verifyFingerprint(
    Employee employee,
  ) async {
    AppLogger.instance.info(
      'Verifying fingerprint for employee: ${employee.employeeId}',
      source: AppLogger.sourceFingerprint,
    );

    // Simulate capture delay
    await Future.delayed(const Duration(milliseconds: 1500));

    // Simulate fingerprint verification
    // 70% success rate for demo
    final bool isVerified;
    final double similarity;

    if (_random.nextDouble() > 0.3) {
      similarity = 0.80 + (_random.nextDouble() * 0.20);
      isVerified = true;
    } else {
      similarity = _random.nextDouble() * 0.79;
      isVerified = false;
    }

    AppLogger.instance.logBiometric(
      'FingerprintScan',
      employee.employeeId,
      isVerified,
      details: 'similarity: ${similarity.toStringAsFixed(3)}',
    );

    return FingerprintVerificationResult(
      isVerified: isVerified,
      similarity: similarity,
      employee: employee,
    );
  }

  /// Generate fingerprint template for storage
  /// In production, this would be from actual scanner
  String generateFingerprintTemplate() {
    // Generate a simulated fingerprint template
    // In production, this would come from actual hardware
    return List.generate(
      20,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  // ==================== Simulation Helpers ====================

  String _simulateFingerprintCapture() {
    // Generate simulated fingerprint template
    return List.generate(
      20,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  double _simulateFingerprintMatch(String captured, String stored) {
    if (captured == stored) {
      return 1.0;
    }

    // Calculate similarity based on matching characters
    int matchingChars = 0;
    final minLength = captured.length < stored.length
        ? captured.length
        : stored.length;

    for (int i = 0; i < minLength; i++) {
      if (captured[i] == stored[i]) {
        matchingChars++;
      }
    }

    // Add some randomness for simulation
    double baseSimilarity = matchingChars / minLength;
    double variation = (_random.nextDouble() * 0.1) - 0.05;

    return (baseSimilarity + variation).clamp(0.0, 1.0);
  }

  /// Check scanner status
  Future<ScannerStatus> getScannerStatus() async {
    try {
      final result = await _channel.invokeMethod<String>('getScannerStatus');
      switch (result) {
        case 'ready':
          return ScannerStatus.ready;
        case 'busy':
          return ScannerStatus.busy;
        case 'error':
          return ScannerStatus.error;
        default:
          return ScannerStatus.unknown;
      }
    } on PlatformException {
      return ScannerStatus.ready;
    } catch (e) {
      return ScannerStatus.ready;
    }
  }
}

/// Fingerprint Verification Result
class FingerprintVerificationResult {
  final bool isVerified;
  final double similarity;
  final Employee employee;

  FingerprintVerificationResult({
    required this.isVerified,
    required this.similarity,
    required this.employee,
  });

  @override
  String toString() {
    return 'FingerprintVerificationResult(isVerified: $isVerified, similarity: ${similarity.toStringAsFixed(2)}, employee: ${employee.name})';
  }
}

/// Scanner Status Enum
enum ScannerStatus { ready, busy, error, unknown }
