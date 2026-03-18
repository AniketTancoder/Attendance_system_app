import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/employee.dart';
import '../models/attendance.dart';
import '../services/attendance_service.dart';
import '../widgets/animated_clock.dart';
import '../utils/app_constants.dart';

/// Verification Success Screen
/// Displays employee info, attendance recorded, and current time
/// Auto navigates back to MainAttendanceScreen after 3 seconds
class SuccessScreen extends StatefulWidget {
  final Employee employee;

  const SuccessScreen({super.key, required this.employee});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen>
    with TickerProviderStateMixin {
  late AnimationController _checkmarkController;
  late AnimationController _slideController;
  late Animation<double> _checkmarkAnimation;
  late Animation<Offset> _slideAnimation;

  AttendanceRecordResult? _attendanceResult;
  bool _isRecording = true;

  @override
  void initState() {
    super.initState();

    // Checkmark animation
    _checkmarkController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _checkmarkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkmarkController, curve: Curves.elasticOut),
    );

    // Slide animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    // Start animations
    _checkmarkController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _slideController.forward();
    });

    // Record attendance
    _recordAttendance();

    // Auto navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(
          context,
        ).pushReplacementNamed(AppConstants.mainAttendanceScreen);
      }
    });
  }

  Future<void> _recordAttendance() async {
    final result = await AttendanceService.instance.recordAttendance(
      widget.employee,
    );

    if (mounted) {
      setState(() {
        _attendanceResult = result;
        _isRecording = false;
      });
    }
  }

  @override
  void dispose() {
    _checkmarkController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.successColor.withValues(alpha: 0.1),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.successColor.withValues(alpha: 0.2),
                AppTheme.backgroundColor,
              ],
            ),
          ),
          child: Column(
            children: [
              const Spacer(flex: 1),

              // Logo at top
              Image.asset('assets/images/asdr_logo.png', width: 60, height: 60),

              const SizedBox(height: 16),

              // Success Animation
              AnimatedBuilder(
                animation: _checkmarkAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _checkmarkAnimation.value,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        color: AppTheme.successColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.successColor.withValues(alpha: 0.4),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 100,
                        color: Colors.white,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // Success Message
              const Text(
                'Attendance Recorded',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.successColor,
                ),
              ),

              const SizedBox(height: 8),
              Text(
                _attendanceResult?.isCheckIn == true
                    ? 'Check-In Successful'
                    : _attendanceResult?.isCheckIn == false
                    ? 'Check-Out Successful'
                    : 'Recording...',
                style: const TextStyle(
                  fontSize: 18,
                  color: AppTheme.textSecondary,
                ),
              ),

              const Spacer(flex: 1),

              // Employee Info Card
              SlideTransition(
                position: _slideAnimation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppTheme.mediumShadow,
                    ),
                    child: Column(
                      children: [
                        // Employee Photo
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: AppTheme.successColor,
                          child: Text(
                            widget.employee.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 40,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Employee Name
                        Text(
                          widget.employee.name,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // Employee ID
                        Text(
                          'ID: ${widget.employee.employeeId}',
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppTheme.textSecondary,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // Designation
                        Text(
                          widget.employee.designation,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.accentColor,
                          ),
                        ),

                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 24),

                        // Current Time
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.access_time,
                              color: AppTheme.textSecondary,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            AnimatedClock(showDate: false, fontSize: 28),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Status Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.successColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppTheme.successColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _attendanceResult?.isCheckIn == true
                                    ? 'Checked In'
                                    : _attendanceResult?.isCheckIn == false
                                    ? 'Checked Out'
                                    : 'Recording...',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.successColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Spacer(flex: 1),

              // Auto redirect message
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Redirecting to main screen...',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
