import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';
import '../models/employee.dart';
import '../services/local_storage_service.dart';
import '../services/face_recognition_service.dart';
import '../services/fingerprint_service.dart';
import '../utils/app_constants.dart';

/// Registration Screen
/// Form to register new employees with face and fingerprint data
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _employeeIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _designationController = TextEditingController();

  int _currentStep = 0;
  bool _isCapturingFace = false;
  bool _isCapturingFingerprint = false;
  bool _isRegistering = false;
  bool _isFaceCaptured = false;
  bool _isFingerprintCaptured = false;
  List<double>? _faceVector;
  String? _fingerprintTemplate;

  @override
  void dispose() {
    _employeeIdController.dispose();
    _nameController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _captureFace() async {
    setState(() => _isCapturingFace = true);

    // Simulate face capture
    await Future.delayed(const Duration(seconds: 1));
    _faceVector = await FaceRecognitionService.instance.captureFace();

    setState(() {
      _isCapturingFace = false;
      _isFaceCaptured = true;
      _currentStep = 1;
    });
  }

  Future<void> _captureFingerprint() async {
    setState(() => _isCapturingFingerprint = true);

    // Simulate fingerprint capture
    await Future.delayed(const Duration(seconds: 1));
    _fingerprintTemplate = FingerprintService.instance
        .generateFingerprintTemplate();

    setState(() {
      _isCapturingFingerprint = false;
      _isFingerprintCaptured = true;
      _currentStep = 2;
    });
  }

  Future<void> _registerEmployee() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isFaceCaptured || !_isFingerprintCaptured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture face and fingerprint')),
      );
      return;
    }

    setState(() => _isRegistering = true);

    try {
      final employee = Employee(
        employeeId: _employeeIdController.text.trim(),
        name: _nameController.text.trim(),
        designation: _designationController.text.trim(),
        faceVector: _faceVector,
        fingerprintTemplate: _fingerprintTemplate,
      );

      await LocalStorageService.instance.saveEmployee(employee);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Employee registered successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );

        // Navigate back to main screen
        Navigator.of(
          context,
        ).pushReplacementNamed(AppConstants.mainAttendanceScreen);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      setState(() => _isRegistering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Employee Registration',
          style: TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(32),
          child: Row(
            children: [
              // Left Side - Form
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Register New Employee',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Fill in employee details',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Employee ID
                        TextFormField(
                          controller: _employeeIdController,
                          decoration: const InputDecoration(
                            labelText: 'Employee ID',
                            prefixIcon: Icon(Icons.badge),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter employee ID';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Name
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Designation
                        TextFormField(
                          controller: _designationController,
                          decoration: const InputDecoration(
                            labelText: 'Designation',
                            prefixIcon: Icon(Icons.work),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter designation';
                            }
                            return null;
                          },
                        ),

                        const Spacer(),

                        // Register Button
                        PrimaryButton(
                          text: 'Register Employee',
                          icon: Icons.person_add,
                          isLoading: _isRegistering,
                          onPressed: _registerEmployee,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 32),

              // Right Side - Capture Steps
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppTheme.softShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Biometric Capture',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Capture face and fingerprint',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Step 1 - Face Capture
                      _StepCard(
                        stepNumber: 1,
                        title: 'Capture Face',
                        description: 'Position face in camera view',
                        icon: Icons.face,
                        isActive: _currentStep >= 0,
                        isCompleted: _isFaceCaptured,
                        isLoading: _isCapturingFace,
                        onTap: _isFaceCaptured ? null : _captureFace,
                      ),

                      const SizedBox(height: 16),

                      // Connector
                      Container(
                        height: 30,
                        width: 2,
                        margin: const EdgeInsets.only(left: 28),
                        color: _isFaceCaptured
                            ? AppTheme.successColor
                            : Colors.grey.shade300,
                      ),

                      const SizedBox(height: 16),

                      // Step 2 - Fingerprint Capture
                      _StepCard(
                        stepNumber: 2,
                        title: 'Capture Fingerprint',
                        description: 'Place finger on scanner',
                        icon: Icons.fingerprint,
                        isActive: _currentStep >= 1,
                        isCompleted: _isFingerprintCaptured,
                        isLoading: _isCapturingFingerprint,
                        onTap: _isFingerprintCaptured
                            ? null
                            : _captureFingerprint,
                      ),

                      const Spacer(),

                      // Progress indicator
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isFaceCaptured && _isFingerprintCaptured
                                  ? Icons.check_circle
                                  : Icons.info_outline,
                              color: _isFaceCaptured && _isFingerprintCaptured
                                  ? AppTheme.successColor
                                  : AppTheme.primaryColor,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _isFaceCaptured && _isFingerprintCaptured
                                    ? 'Ready to register'
                                    : 'Complete both captures to register',
                                style: TextStyle(
                                  color:
                                      _isFaceCaptured && _isFingerprintCaptured
                                      ? AppTheme.successColor
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Step Card Widget
class _StepCard extends StatelessWidget {
  final int stepNumber;
  final String title;
  final String description;
  final IconData icon;
  final bool isActive;
  final bool isCompleted;
  final bool isLoading;
  final VoidCallback? onTap;

  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.icon,
    required this.isActive,
    required this.isCompleted,
    required this.isLoading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primaryColor.withValues(alpha: 0.05)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isCompleted
                ? AppTheme.successColor
                : isActive
                ? AppTheme.primaryColor
                : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            // Step Number
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppTheme.successColor
                    : isActive
                    ? AppTheme.primaryColor
                    : Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 28)
                    : Text(
                        '$stepNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Icon
            Icon(
              icon,
              size: 32,
              color: isActive ? AppTheme.primaryColor : Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}
