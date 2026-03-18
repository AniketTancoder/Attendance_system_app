import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/face_frame.dart';
import '../models/employee.dart';
import '../services/face_recognition_service.dart';
import '../utils/app_constants.dart';

/// Face Scan Screen
/// Displays camera preview placeholder with face detection frame overlay
class FaceScanScreen extends StatefulWidget {
  final Employee employee;

  const FaceScanScreen({super.key, required this.employee});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  bool _isScanning = false;
  bool _isVerified = false;
  String _statusMessage = 'Align your face inside the frame';
  double _similarity = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat(reverse: true);
    
    // Start scanning after a short delay
    Future.delayed(const Duration(milliseconds: 500), _startScanning);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _startScanning() async {
    setState(() {
      _isScanning = true;
      _statusMessage = 'Scanning face...';
    });

    // Simulate face verification
    final result = await FaceRecognitionService.instance.simulateVerification(
      widget.employee,
    );

    setState(() {
      _isScanning = false;
      _similarity = result.similarity;
      _isVerified = result.isVerified;
      
      if (_isVerified) {
        _statusMessage = 'Face Verified!';
      } else {
        _statusMessage = 'Face Not Matched';
      }
    });

    // Navigate based on result
    await Future.delayed(const Duration(milliseconds: 1000));
    
    if (mounted) {
      if (_isVerified) {
        Navigator.of(context).pushReplacementNamed(
          AppConstants.fingerprintScanScreen,
          arguments: widget.employee,
        );
      } else {
        Navigator.of(context).pushReplacementNamed(
          AppConstants.failureScreen,
          arguments: {'type': 'face', 'employee': widget.employee},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColor.withValues(alpha: 0.1),
                AppTheme.backgroundColor,
              ],
            ),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: const Icon(Icons.arrow_back),
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text(
                        'Face Verification',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person,
                            size: 20,
                            color: AppTheme.primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.employee.employeeId,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Main Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Row(
                    children: [
                      // Camera Preview / Face Frame
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: AppTheme.mediumShadow,
                          ),
                          child: Stack(
                            children: [
                              // Camera preview placeholder
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.grey.shade800,
                                        Colors.grey.shade900,
                                      ],
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt,
                                        size: 80,
                                        color: Colors.white.withValues(alpha: 0.3),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'Camera Preview',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.5),
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              
                              // Face Frame Overlay
                              Center(
                                child: FaceFrame(
                                  size: 280,
                                  isScanning: _isScanning,
                                ),
                              ),
                              
                              // Face alignment guides
                              Center(
                                child: FaceFrameOverlay(
                                  showGuides: !_isVerified,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 32),
                      
                      // Right Panel - Status
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: AppTheme.softShadow,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Employee Info
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 40,
                                      backgroundColor: AppTheme.primaryColor,
                                      child: Text(
                                        widget.employee.name.substring(0, 1).toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 32,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      widget.employee.name,
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.employee.designation,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              const SizedBox(height: 32),
                              
                              // Status Message
                              AnimatedBuilder(
                                animation: _pulseAnimation,
                                builder: (context, child) {
                                  return Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _isVerified
                                          ? AppTheme.successColor.withValues(alpha: 0.1)
                                          : _isScanning
                                              ? AppTheme.accentColor.withValues(alpha: 0.1)
                                              : AppTheme.errorColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: _isVerified
                                            ? AppTheme.successColor
                                            : _isScanning
                                                ? AppTheme.accentColor
                                                : AppTheme.errorColor,
                                        width: 2,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        if (_isScanning)
                                          SizedBox(
                                            width: 40,
                                            height: 40,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                AppTheme.accentColor,
                                              ),
                                            ),
                                          )
                                        else if (_isVerified)
                                          const Icon(
                                            Icons.check_circle,
                                            size: 48,
                                            color: AppTheme.successColor,
                                          )
                                        else if (_similarity > 0)
                                          const Icon(
                                            Icons.error,
                                            size: 48,
                                            color: AppTheme.errorColor,
                                          )
                                        else
                                          Icon(
                                            Icons.face,
                                            size: 48,
                                            color: AppTheme.primaryColor.withValues(alpha: 0.5),
                                          ),
                                        const SizedBox(height: 16),
                                        Text(
                                          _statusMessage,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: _isVerified
                                                ? AppTheme.successColor
                                                : _isScanning
                                                    ? AppTheme.accentColor
                                                    : AppTheme.errorColor,
                                          ),
                                        ),
                                        if (_similarity > 0) ...[
                                          const SizedBox(height: 12),
                                          Text(
                                            'Similarity: ${(_similarity * 100).toStringAsFixed(1)}%',
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                              
                              const SizedBox(height: 24),
                              
                              // Instructions
                              const Text(
                                'Position your face within the frame\nand look at the camera',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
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
            ],
          ),
        ),
      ),
    );
  }
}
