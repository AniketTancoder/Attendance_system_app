import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart'; // ✅ Lucide Icons import
import '../theme/app_theme.dart';
import '../services/local_storage_service.dart';
import '../models/employee.dart';
import '../utils/app_constants.dart';

/// Verification Status Enum
enum VerificationStatus { idle, scanning, success, failed, locked }

/// Main Attendance Screen
/// Two-column layout: Date/Time box on left, Attendance box on right
class MainAttendanceScreen extends StatefulWidget {
  const MainAttendanceScreen({super.key});

  @override
  State<MainAttendanceScreen> createState() => _MainAttendanceScreenState();
}

class _MainAttendanceScreenState extends State<MainAttendanceScreen> {
  final TextEditingController _employeeIdController = TextEditingController();
  final FocusNode _employeeIdFocus = FocusNode();

  VerificationStatus faceStatus = VerificationStatus.idle;
  VerificationStatus fingerprintStatus = VerificationStatus.locked;
  bool _isVerifying = false;
  Employee? _foundEmployee;

  @override
  void dispose() {
    _employeeIdController.dispose();
    _employeeIdFocus.dispose();
    super.dispose();
  }

  void _navigateToRegistration() {
    Navigator.of(context).pushNamed(AppConstants.registrationScreen);
  }

  void _navigateToFaceScan() {
    final dummyEmployee = Employee(
      employeeId: 'TEST001',
      name: 'Test User',
      designation: 'Tester',
    );
    Navigator.of(
      context,
    ).pushNamed(AppConstants.faceScanScreen, arguments: dummyEmployee);
  }

  void _navigateToFingerprintScan() {
    final dummyEmployee = Employee(
      employeeId: 'TEST001',
      name: 'Test User',
      designation: 'Tester',
    );
    Navigator.of(
      context,
    ).pushNamed(AppConstants.fingerprintScanScreen, arguments: dummyEmployee);
  }

  void _navigateToDeviceStatus() {
    Navigator.of(context).pushNamed(AppConstants.deviceStatusScreen);
  }

  void _navigateToSuccess() {
    final dummyEmployee = Employee(
      employeeId: 'TEST001',
      name: 'Test User',
      designation: 'Tester',
    );
    Navigator.of(
      context,
    ).pushNamed(AppConstants.successScreen, arguments: dummyEmployee);
  }

  void _navigateToFailure() {
    final args = {
      'employeeId': 'TEST001',
      'errorMessage': 'Verification Failed',
    };
    Navigator.of(
      context,
    ).pushNamed(AppConstants.failureScreen, arguments: args);
  }

  void _validateAndStartVerification() async {
    final employeeId = _employeeIdController.text.trim();

    if (employeeId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter Employee ID'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isVerifying = true;
      faceStatus = VerificationStatus.idle;
      fingerprintStatus = VerificationStatus.locked;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    final employee = LocalStorageService.instance.getEmployee(employeeId);

    setState(() {
      _isVerifying = false;
      _foundEmployee = employee;

      if (employee == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Employee Not Registered'),
            backgroundColor: Colors.red,
          ),
        );
      } else {
        faceStatus = VerificationStatus.idle;
      }
    });
  }

  void _onFaceBoxTapped() {
    if (faceStatus == VerificationStatus.idle ||
        faceStatus == VerificationStatus.failed) {
      if (_foundEmployee != null) {
        setState(() {
          faceStatus = VerificationStatus.scanning;
        });
        Navigator.of(context)
            .pushNamed(AppConstants.faceScanScreen, arguments: _foundEmployee)
            .then((result) {
              if (result == true) {
                setState(() {
                  faceStatus = VerificationStatus.success;
                  fingerprintStatus = VerificationStatus.idle;
                });
              } else {
                setState(() {
                  faceStatus = VerificationStatus.failed;
                });
              }
            });
      }
    }
  }

  void _onFingerprintBoxTapped() {
    if (fingerprintStatus == VerificationStatus.idle ||
        fingerprintStatus == VerificationStatus.failed) {
      if (_foundEmployee != null) {
        setState(() {
          fingerprintStatus = VerificationStatus.scanning;
        });
        Navigator.of(context)
            .pushNamed(
              AppConstants.fingerprintScanScreen,
              arguments: _foundEmployee,
            )
            .then((result) {
              if (result == true) {
                setState(() {
                  fingerprintStatus = VerificationStatus.success;
                });
              } else {
                setState(() {
                  fingerprintStatus = VerificationStatus.failed;
                });
              }
            });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              // Left Side - Date/Time Box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Image.asset('assets/images/asdr_logo.png', width: 300),
                      const SizedBox(height: 50),

                      // Time
                      Text(
                        TimeOfDay.now().format(context),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Date
                      Text(
                        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                        style: const TextStyle(
                          fontSize: 20,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // System Online Indicator
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.checkCircle2, // ✅ Updated
                              color: AppTheme.successColor,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'System Online',
                              style: TextStyle(
                                color: AppTheme.successColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 50),

                      // Register Button
                      OutlinedButton.icon(
                        onPressed: _navigateToRegistration,
                        icon: const Icon(LucideIcons.userPlus), // ✅ Updated
                        label: const Text('Register'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Navigation Buttons for UI Testing
                      const Text(
                        'UI Testing',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 70,
                            child: OutlinedButton(
                              onPressed: _navigateToFaceScan,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                              ),
                              child: const Text(
                                'Face',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 70,
                            child: OutlinedButton(
                              onPressed: _navigateToFingerprintScan,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                              ),
                              child: const Text(
                                'Finger',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 70,
                            child: OutlinedButton(
                              onPressed: _navigateToDeviceStatus,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                              ),
                              child: const Text(
                                'Status',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 70,
                            child: OutlinedButton(
                              onPressed: _navigateToSuccess,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                              ),
                              child: const Text(
                                'Success',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 70,
                            child: OutlinedButton(
                              onPressed: _navigateToFailure,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 4,
                                ),
                              ),
                              child: const Text(
                                'Fail',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 24),

              // Right Side - Attendance Box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Screen Title
                      const Text(
                        'Smart Attendance System',
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1e3a8a),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Employee ID Input Field
                      SizedBox(
                        width: 420,
                        height: 60,
                        child: TextField(
                          controller: _employeeIdController,
                          focusNode: _employeeIdFocus,
                          style: const TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(
                            hintText: 'Enter Employee ID',
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.grey.shade300,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF1e3a8a),
                                width: 2,
                              ),
                            ),
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[a-zA-Z0-9]'),
                            ),
                            LengthLimitingTextInputFormatter(20),
                          ],
                          onSubmitted: (_) => _validateAndStartVerification(),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Start Verification Button
                      GestureDetector(
                        onTap: _isVerifying
                            ? null
                            : _validateAndStartVerification,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 300,
                          height: 70,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1e3a8a), Color(0xFF06b6d4)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF1e3a8a,
                                ).withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Center(
                            child: _isVerifying
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Start Verification',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 50),

                      // Face and Fingerprint Verification Circles
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VerificationBox(
                                title: 'Face Verification',
                                icon: LucideIcons.scanFace, // ✅ Updated
                                status: faceStatus,
                                enabled:
                                    _foundEmployee != null &&
                                    faceStatus != VerificationStatus.scanning,
                                onTap: _onFaceBoxTapped,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Face Verification',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 80),

                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VerificationBox(
                                title: 'Fingerprint Verification',
                                icon: LucideIcons.fingerprint, // ✅ Updated
                                status: fingerprintStatus,
                                enabled:
                                    faceStatus == VerificationStatus.success &&
                                    fingerprintStatus !=
                                        VerificationStatus.scanning,
                                onTap: _onFingerprintBoxTapped,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Fingerprint Verification',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ],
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

/// Verification Box Widget
/// Reusable widget for face and fingerprint verification cards
class VerificationBox extends StatefulWidget {
  final String title;
  final IconData icon;
  final VerificationStatus status;
  final bool enabled;
  final VoidCallback onTap;

  const VerificationBox({
    super.key,
    required this.title,
    required this.icon,
    required this.status,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<VerificationBox> createState() => _VerificationBoxState();
}

class _VerificationBoxState extends State<VerificationBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getBackgroundColor() {
    switch (widget.status) {
      case VerificationStatus.success:
        return Colors.green.shade50;
      case VerificationStatus.failed:
        return Colors.red.shade50;
      case VerificationStatus.scanning:
        return Colors.blue.shade50;
      case VerificationStatus.locked:
        return Colors.grey.shade100;
      case VerificationStatus.idle:
        return widget.enabled ? Colors.white : Colors.grey.shade100;
    }
  }

  Color _getBorderColor() {
    switch (widget.status) {
      case VerificationStatus.success:
        return Colors.green;
      case VerificationStatus.failed:
        return Colors.red;
      case VerificationStatus.scanning:
        return Colors.blue;
      case VerificationStatus.locked:
        return Colors.grey.shade300;
      case VerificationStatus.idle:
        return widget.enabled ? const Color(0xFF1e3a8a) : Colors.grey.shade300;
    }
  }

  IconData _getDisplayIcon() {
    switch (widget.status) {
      case VerificationStatus.success:
        return LucideIcons.checkCircle; // ✅ Updated
      case VerificationStatus.failed:
        return LucideIcons.xCircle;    // ✅ Updated
      case VerificationStatus.scanning:
        return widget.icon;
      case VerificationStatus.locked:
        return widget.icon;
      case VerificationStatus.idle:
        return widget.icon;
    }
  }

  Color _getIconColor() {
    switch (widget.status) {
      case VerificationStatus.success:
        return Colors.green;
      case VerificationStatus.failed:
        return Colors.red;
      case VerificationStatus.scanning:
        return Colors.blue;
      case VerificationStatus.locked:
        return Colors.grey;
      case VerificationStatus.idle:
        return widget.enabled ? const Color(0xFF1e3a8a) : Colors.grey;
    }
  }

  String _getStatusText() {
    switch (widget.status) {
      case VerificationStatus.success:
        return widget.title.contains('Face')
            ? 'Face Verified'
            : 'Fingerprint Verified';
      case VerificationStatus.failed:
        return widget.title.contains('Face')
            ? 'Face Not Matched'
            : 'Fingerprint Not Matched';
      case VerificationStatus.scanning:
        return widget.title.contains('Face')
            ? 'Scanning face...'
            : 'Scanning fingerprint...';
      case VerificationStatus.locked:
        return 'Waiting for face verification';
      case VerificationStatus.idle:
        return widget.enabled
            ? 'Tap to scan ${widget.title.toLowerCase().contains('face') ? 'face' : 'fingerprint'}'
            : 'Enter Employee ID first';
    }
  }

  Widget _buildScanningAnimation() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1.2),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Icon(
            widget.title.contains('Face')
                ? LucideIcons.scanFace    // ✅ Updated
                : LucideIcons.fingerprint, // ✅ Updated
            size: 55,
            color: Colors.blue,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.enabled
          ? (_) {
              _animationController.forward();
            }
          : null,
      onTapUp: widget.enabled
          ? (_) {
              _animationController.reverse();
              widget.onTap();
            }
          : null,
      onTapCancel: widget.enabled
          ? () {
              _animationController.reverse();
            }
          : null,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(scale: _scaleAnimation.value, child: child);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            shape: BoxShape.circle,
            border: Border.all(color: _getBorderColor(), width: 3),
            boxShadow: [
              BoxShadow(
                color: _getBorderColor().withValues(alpha: 0.3),
                blurRadius: widget.status == VerificationStatus.scanning
                    ? 20
                    : 10,
                spreadRadius: widget.status == VerificationStatus.scanning
                    ? 2
                    : 0,
              ),
            ],
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: widget.status == VerificationStatus.scanning
                ? _buildScanningAnimation()
                : Icon(
                    _getDisplayIcon(),
                    size: 55,
                    color: _getIconColor(),
                    key: const ValueKey('icon'),
                  ),
          ),
        ),
      ),
    );
  }
}