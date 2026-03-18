import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/fingerprint_animation.dart';
import '../models/employee.dart';
import '../services/fingerprint_service.dart';
import '../utils/app_constants.dart';

/// Fingerprint Scan Screen
/// Displays fingerprint scanner UI with scanning progress animation
class FingerprintScanScreen extends StatefulWidget {
  final Employee employee;

  const FingerprintScanScreen({super.key, required this.employee});

  @override
  State<FingerprintScanScreen> createState() => _FingerprintScanScreenState();
}

class _FingerprintScanScreenState extends State<FingerprintScanScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  bool _isScanning = false;
  bool _isVerified = false;
  String _statusMessage = 'Place finger on scanner';
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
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
      _statusMessage = 'Scanning fingerprint...';
    });

    // Simulate progress
    for (int i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 30));
      if (mounted) {
        setState(() => _progress = i / 100);
      }
    }

    // Verify fingerprint
    final result = await FingerprintService.instance.verifyFingerprint(
      widget.employee,
    );

    setState(() {
      _isScanning = false;
      _progress = 1.0;
      _isVerified = result.isVerified;

      if (_isVerified) {
        _statusMessage = 'Fingerprint Verified!';
      } else {
        _statusMessage = 'Fingerprint Not Matched';
      }
    });

    // Navigate based on result
    await Future.delayed(const Duration(milliseconds: 1000));

    if (mounted) {
      if (_isVerified) {
        Navigator.of(context).pushReplacementNamed(
          AppConstants.successScreen,
          arguments: widget.employee,
        );
      } else {
        Navigator.of(context).pushReplacementNamed(
          AppConstants.failureScreen,
          arguments: {'type': 'fingerprint', 'employee': widget.employee},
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
                AppTheme.accentColor.withValues(alpha: 0.1),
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
                        'Fingerprint Verification',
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
                        color: AppTheme.accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person,
                            size: 20,
                            color: AppTheme.accentColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.employee.employeeId,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accentColor,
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
                      // Fingerprint Scanner Area
                      Expanded(
                        flex: 1,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: AppTheme.mediumShadow,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Fingerprint Animation
                              FingerprintAnimation(
                                size: 200,
                                isScanning: _isScanning,
                                primaryColor: AppTheme.accentColor,
                                secondaryColor: AppTheme.primaryColor,
                              ),

                              const SizedBox(height: 32),

                              // Progress Indicator
                              if (_isScanning || _progress > 0)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 48,
                                  ),
                                  child: Column(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: _progress,
                                          minHeight: 8,
                                          backgroundColor: Colors.grey.shade200,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppTheme.accentColor,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${(_progress * 100).toInt()}%',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              const SizedBox(height: 32),

                              // Instructions
                              Text(
                                _isScanning
                                    ? 'Keep your finger on the scanner'
                                    : 'Place finger on scanner',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: _isScanning
                                      ? AppTheme.accentColor
                                      : AppTheme.textSecondary,
                                  fontWeight: FontWeight.w500,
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
                                  color: AppTheme.accentColor.withValues(
                                    alpha: 0.05,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 40,
                                      backgroundColor: AppTheme.accentColor,
                                      child: Text(
                                        widget.employee.name
                                            .substring(0, 1)
                                            .toUpperCase(),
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

                              // Verification Status
                              AnimatedBuilder(
                                animation: _pulseAnimation,
                                builder: (context, child) {
                                  return Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: _isVerified
                                          ? AppTheme.successColor.withValues(
                                              alpha: 0.1,
                                            )
                                          : _isScanning
                                          ? AppTheme.accentColor.withValues(
                                              alpha: 0.1,
                                            )
                                          : AppTheme.errorColor.withValues(
                                              alpha: 0.1,
                                            ),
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
                                          const SizedBox(
                                            width: 48,
                                            height: 48,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 4,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppTheme.accentColor,
                                                  ),
                                            ),
                                          )
                                        else if (_isVerified)
                                          const Icon(
                                            Icons.check_circle,
                                            size: 56,
                                            color: AppTheme.successColor,
                                          )
                                        else if (_progress > 0)
                                          const Icon(
                                            Icons.error,
                                            size: 56,
                                            color: AppTheme.errorColor,
                                          )
                                        else
                                          Icon(
                                            Icons.fingerprint,
                                            size: 56,
                                            color: AppTheme.accentColor
                                                .withValues(alpha: 0.5),
                                          ),
                                        const SizedBox(height: 16),
                                        Text(
                                          _statusMessage,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            color: _isVerified
                                                ? AppTheme.successColor
                                                : _isScanning
                                                ? AppTheme.accentColor
                                                : AppTheme.errorColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 24),

                              // Additional Info
                              const Text(
                                'Place your finger firmly on the\nfingerprint scanner',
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
