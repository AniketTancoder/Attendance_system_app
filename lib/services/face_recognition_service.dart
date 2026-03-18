import 'dart:math';
import '../models/employee.dart';
import '../utils/app_constants.dart';
import 'logger_service.dart';

/// Face Recognition Service
/// Simulates face verification logic for the attendance system
class FaceRecognitionService {
  static FaceRecognitionService? _instance;
  final Random _random = Random();

  FaceRecognitionService._();

  static FaceRecognitionService get instance {
    _instance ??= FaceRecognitionService._();
    return _instance!;
  }

  /// Initialize the face recognition system
  Future<bool> initialize() async {
    AppLogger.instance.info(
      'Initializing FaceRecognitionService...',
      source: AppLogger.sourceFaceRecognition,
    );

    // Simulate initialization delay
    await Future.delayed(const Duration(milliseconds: 500));

    AppLogger.instance.info(
      'FaceRecognitionService initialized successfully',
      source: AppLogger.sourceFaceRecognition,
    );
    return true;
  }

  /// Capture face and generate face vector
  /// Returns a simulated face vector (128-dimensional)
  Future<List<double>> captureFace() async {
    AppLogger.instance.debug(
      'Capturing face...',
      source: AppLogger.sourceFaceRecognition,
    );

    // Simulate capture delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate a random face vector for simulation
    // In production, this would come from actual camera/ML processing
    final faceVector = List.generate(128, (_) => _random.nextDouble());

    AppLogger.instance.debug(
      'Face captured successfully, vector size: ${faceVector.length}',
      source: AppLogger.sourceFaceRecognition,
    );

    return faceVector;
  }

  /// Verify face against stored template
  /// Returns similarity score between 0.0 and 1.0
  Future<double> verifyFace({
    required List<double> capturedFace,
    required List<double> storedFace,
  }) async {
    AppLogger.instance.debug(
      'Verifying face against stored template...',
      source: AppLogger.sourceFaceRecognition,
    );

    // Simulate verification processing time
    await Future.delayed(const Duration(milliseconds: 1000));

    if (capturedFace.length != storedFace.length) {
      AppLogger.instance.warning(
        'Face vector length mismatch: captured=${capturedFace.length}, stored=${storedFace.length}',
        source: AppLogger.sourceFaceRecognition,
      );
      return 0.0;
    }

    // Calculate cosine similarity between face vectors
    double dotProduct = 0.0;
    double norm1 = 0.0;
    double norm2 = 0.0;

    for (int i = 0; i < capturedFace.length; i++) {
      dotProduct += capturedFace[i] * storedFace[i];
      norm1 += capturedFace[i] * capturedFace[i];
      norm2 += storedFace[i] * storedFace[i];
    }

    if (norm1 == 0 || norm2 == 0) {
      AppLogger.instance.warning(
        'Invalid face vector (zero norm)',
        source: AppLogger.sourceFaceRecognition,
      );
      return 0.0;
    }

    double similarity = dotProduct / (sqrt(norm1) * sqrt(norm2));

    // Add some randomness for simulation purposes
    // In production, this would be deterministic
    final simulatedVariation = (_random.nextDouble() * 0.1) - 0.05;
    similarity = (similarity + simulatedVariation).clamp(0.0, 1.0);

    AppLogger.instance.info(
      'Face verification completed, similarity: ${similarity.toStringAsFixed(3)}',
      source: AppLogger.sourceFaceRecognition,
    );

    return similarity;
  }

  /// Simulate face verification with random score
  /// Used for demonstration/testing purposes
  Future<FaceVerificationResult> simulateVerification(Employee employee) async {
    AppLogger.instance.info(
      'Starting face verification for employee: ${employee.employeeId}',
      source: AppLogger.sourceFaceRecognition,
    );

    // Simulate capture and verification process
    await Future.delayed(const Duration(milliseconds: 1500));

    // Generate a random similarity score
    // Bias towards successful verification for demo purposes
    final double similarity;
    if (_random.nextDouble() > 0.3) {
      // 70% chance of successful verification
      similarity = 0.75 + (_random.nextDouble() * 0.25);
    } else {
      // 30% chance of failed verification
      similarity = _random.nextDouble() * 0.74;
    }

    final bool isVerified = similarity >= AppConstants.faceSimilarityThreshold;

    AppLogger.instance.logBiometric(
      'FaceScan',
      employee.employeeId,
      isVerified,
      details:
          'similarity: ${similarity.toStringAsFixed(3)}, threshold: ${AppConstants.faceSimilarityThreshold}',
    );

    return FaceVerificationResult(
      isVerified: isVerified,
      similarity: similarity,
      employee: employee,
    );
  }

  /// Check if face is properly aligned in the frame
  /// Returns alignment score
  Future<double> checkFaceAlignment({
    required double faceX,
    required double faceY,
    required double faceWidth,
    required double faceHeight,
    required double frameWidth,
    required double frameHeight,
  }) async {
    AppLogger.instance.debug(
      'Checking face alignment...',
      source: AppLogger.sourceFaceRecognition,
    );

    // Simulate alignment check
    await Future.delayed(const Duration(milliseconds: 200));

    // Calculate center alignment
    final double centerX = faceX + (faceWidth / 2);
    final double centerY = faceY + (faceHeight / 2);

    final double frameCenterX = frameWidth / 2;
    final double frameCenterY = frameHeight / 2;

    final double xDiff = (centerX - frameCenterX).abs() / frameCenterX;
    final double yDiff = (centerY - frameCenterY).abs() / frameCenterY;

    // Size should be appropriate (not too small, not too large)
    final double sizeRatio =
        (faceWidth * faceHeight) / (frameWidth * frameHeight);
    final double sizeScore = (sizeRatio - 0.3).abs();

    final double alignmentScore = 1.0 - ((xDiff + yDiff + sizeScore) / 3);

    AppLogger.instance.debug(
      'Face alignment score: ${alignmentScore.toStringAsFixed(3)}',
      source: AppLogger.sourceFaceRecognition,
    );

    return alignmentScore.clamp(0.0, 1.0);
  }
}

/// Face Verification Result
class FaceVerificationResult {
  final bool isVerified;
  final double similarity;
  final Employee employee;

  FaceVerificationResult({
    required this.isVerified,
    required this.similarity,
    required this.employee,
  });

  @override
  String toString() {
    return 'FaceVerificationResult(isVerified: $isVerified, similarity: ${similarity.toStringAsFixed(2)}, employee: ${employee.name})';
  }
}
