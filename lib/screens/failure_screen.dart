import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/employee.dart';
import '../widgets/primary_button.dart';
import '../utils/app_constants.dart';

/// Verification Failed Screen
/// Displays error message and retry button
class FailureScreen extends StatefulWidget {
  final Map<String, dynamic> args;

  const FailureScreen({super.key, required this.args});

  @override
  State<FailureScreen> createState() => _FailureScreenState();
}

class _FailureScreenState extends State<FailureScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late String _failureType;
  late Employee _employee;

  @override
  void initState() {
    super.initState();

    // Get arguments
    _failureType = widget.args['type'] as String? ?? 'face';
    _employee =
        widget.args['employee'] as Employee? ??
        Employee(employeeId: 'N/A', name: 'Unknown', designation: 'N/A');

    // Shake animation
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 24.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    // Start shake animation
    _shakeController.forward();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _retry() {
    // Navigate back to main attendance screen for retry
    Navigator.of(
      context,
    ).pushReplacementNamed(AppConstants.mainAttendanceScreen);
  }

  @override
  Widget build(BuildContext context) {
    final isFaceFailure = _failureType == 'face';
    final icon = isFaceFailure ? Icons.face : Icons.fingerprint;
    final message = isFaceFailure
        ? 'Face Not Matched'
        : 'Fingerprint Not Matched';

    return Scaffold(
      backgroundColor: AppTheme.errorColor.withValues(alpha: 0.1),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.errorColor.withValues(alpha: 0.2),
                AppTheme.backgroundColor,
              ],
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 16),

              // Logo at top
              Image.asset(
                'assets/images/asdr_logo.png',
                width: 60,
                height: 60,
              ),
              
              const SizedBox(height: 16),
              
              // Error Animation
              AnimatedBuilder(
                animation: _shakeAnimation,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      _shakeAnimation.value *
                          ((_shakeController.value * 10).toInt() % 2 == 0
                              ? 1
                              : -1),
                      0,
                    ),
                    child: child,
                  );
                },
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.errorColor.withValues(alpha: 0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.error_outline,
                    size: 100,
                    color: Colors.white,
                  ),
                ),
              ),

                const SizedBox(height: 24),

                // Error Message
                const Text(
                  'Verification Failed',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.errorColor,
                  ),
                ),

                const SizedBox(height: 8),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                // Employee Info Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppTheme.mediumShadow,
                    ),
                    child: Column(
                      children: [
                        // Icon
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            size: 40,
                            color: AppTheme.errorColor,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Employee Details
                        Text(
                          _employee.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'ID: ${_employee.employeeId}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 4),

                      Text(
                        _employee.designation,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.accentColor,
                        ),
                      ),

                        const SizedBox(height: 16),

                        // Error Details
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.errorColor.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.errorColor.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppTheme.errorColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Please try again or contact administrator',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.errorColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Retry Button
                        PrimaryButton(
                          text: 'Retry',
                          icon: Icons.refresh,
                          gradient: AppTheme.errorGradient,
                          onPressed: _retry,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Footer
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pushReplacementNamed(AppConstants.mainAttendanceScreen);
                    },
                    child: const Text(
                      'Return to Home',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
