import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/face_frame.dart';
import '../models/employee.dart';
import '../services/face_recognition_service.dart';
import '../utils/app_constants.dart';

class FaceScanScreen extends StatefulWidget {
  final Employee employee;
  const FaceScanScreen({super.key, required this.employee});

  @override
  State<FaceScanScreen> createState() => _FaceScanScreenState();
}

class _FaceScanScreenState extends State<FaceScanScreen>
    with TickerProviderStateMixin {

  // Pulse animation for status card
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Scan line animation
  late AnimationController _scanLineController;
  late Animation<double> _scanLineAnimation;

  // Success checkmark animation
  late AnimationController _successController;
  late Animation<double> _successAnimation;

  // Shake animation for failure
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  // Fade-in for the whole screen
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Status card scale pop
  late AnimationController _popController;
  late Animation<double> _popAnimation;

  bool _isScanning = false;
  bool _isVerified = false;
  bool _isDone = false;
  String _statusMessage = 'Align your face inside the frame';
  double _similarity = 0.0;

  @override
  void initState() {
    super.initState();

    // Screen fade-in
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();

    // Pulse (breathing effect on status card)
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);

    // Scan line sweep
    _scanLineController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );
    _scanLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanLineController, curve: Curves.easeInOut),
    );

    // Success pop
    _successController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _successAnimation = CurvedAnimation(
      parent: _successController,
      curve: Curves.elasticOut,
    );

    // Shake on failure
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );

    // Status card scale pop
    _popController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _popAnimation = CurvedAnimation(
      parent: _popController,
      curve: Curves.easeOutBack,
    );
    _popController.forward();

    Future.delayed(const Duration(milliseconds: 700), _startScanning);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanLineController.dispose();
    _successController.dispose();
    _shakeController.dispose();
    _fadeController.dispose();
    _popController.dispose();
    super.dispose();
  }

  Future<void> _startScanning() async {
    setState(() {
      _isScanning = true;
      _statusMessage = 'Scanning face...';
    });
    _scanLineController.repeat();

    final result = await FaceRecognitionService.instance.simulateVerification(
      widget.employee,
    );

    _scanLineController.stop();
    _scanLineController.reset();

    setState(() {
      _isScanning = false;
      _isDone = true;
      _similarity = result.similarity;
      _isVerified = result.isVerified;
      _statusMessage = _isVerified ? 'Face Verified!' : 'Face Not Matched';
    });

    if (_isVerified) {
      _successController.forward();
    } else {
      _shakeController.forward();
    }

    await Future.delayed(const Duration(milliseconds: 1200));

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

  Color get _statusColor {
    if (_isVerified) return AppTheme.successColor;
    if (_isScanning) return AppTheme.accentColor;
    return AppTheme.errorColor;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _buildCameraPanel()),
                      const SizedBox(width: 24),
                      Expanded(child: _buildStatusPanel()),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppTheme.softShadow,
              ),
              child: const Icon(Icons.arrow_back_ios_new,
                  size: 18, color: AppTheme.textPrimary),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'Face Verification',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          // Employee ID badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.primaryColor.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.badge_outlined,
                    size: 16, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                Text(
                  widget.employee.employeeId,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.mediumShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Camera background
            Container(
              color: const Color(0xFF1A1A2E),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.camera_alt_outlined,
                      size: 60,
                      color: Colors.white.withValues(alpha: 0.15)),
                  const SizedBox(height: 12),
                  Text(
                    'Camera Preview',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.2),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            // Animated scan line (only while scanning)
            if (_isScanning)
              AnimatedBuilder(
                animation: _scanLineAnimation,
                builder: (context, child) {
                  return Positioned(
                    top: _scanLineAnimation.value *
                        (MediaQuery.of(context).size.height * 0.55),
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppTheme.primaryColor.withValues(alpha: 0.8),
                            AppTheme.accentColor,
                            AppTheme.primaryColor.withValues(alpha: 0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),

            // Face frame overlay
            Center(
              child: FaceFrame(size: 260, isScanning: _isScanning),
            ),

            // Face alignment guides
            Center(
              child: FaceFrameOverlay(showGuides: !_isVerified),
            ),

            // Result overlay (success green / fail red tint)
            if (_isDone)
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                color: _isVerified
                    ? AppTheme.successColor.withValues(alpha: 0.12)
                    : AppTheme.errorColor.withValues(alpha: 0.12),
              ),

            // Corner status badge
            Positioned(
              top: 16,
              right: 16,
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _isScanning ? _pulseAnimation.value : 1.0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isScanning
                            ? AppTheme.accentColor
                            : _isDone && _isVerified
                                ? AppTheme.successColor
                                : _isDone
                                    ? AppTheme.errorColor
                                    : Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isScanning
                                ? 'SCANNING'
                                : _isDone && _isVerified
                                    ? 'VERIFIED'
                                    : _isDone
                                        ? 'FAILED'
                                        : 'READY',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPanel() {
    return ScaleTransition(
      scale: _popAnimation,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppTheme.softShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildEmployeeCard(),
            const SizedBox(height: 24),
            _buildStatusCard(),
            const SizedBox(height: 20),
            _buildInstructions(),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer ring
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      width: 3,
                    ),
                  ),
                ),
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.primaryColor,
                  child: Text(
                    widget.employee.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 30,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              widget.employee.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.employee.designation,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _pulseController,
          _successController,
          _shakeController,
        ]),
        builder: (context, child) {
          // Shake offset on failure
          final shakeOffset = _isDone && !_isVerified
              ? 8.0 *
                  (0.5 - (_shakeAnimation.value - 0.5).abs()) *
                  ((_shakeAnimation.value * 10).round().isEven ? 1 : -1)
              : 0.0;

          return Transform.translate(
            offset: Offset(shakeOffset, 0),
            child: Transform.scale(
              scale: _isVerified
                  ? _successAnimation.value
                  : _isScanning
                      ? _pulseAnimation.value
                      : 1.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _statusColor, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icon area
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: _buildStatusIcon(),
                    ),
                    const SizedBox(height: 12),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        _statusMessage,
                        key: ValueKey(_statusMessage),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _statusColor,
                        ),
                      ),
                    ),
                    if (_similarity > 0) ...[
                      const SizedBox(height: 10),
                      // Similarity progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _similarity,
                          minHeight: 6,
                          backgroundColor:
                              _statusColor.withValues(alpha: 0.15),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_statusColor),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Match: ${(_similarity * 100).toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusIcon() {
    if (_isScanning) {
      return SizedBox(
        key: const ValueKey('scanning'),
        width: 44,
        height: 44,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentColor),
        ),
      );
    } else if (_isVerified) {
      return const Icon(
        key: ValueKey('verified'),
        Icons.check_circle_rounded,
        size: 52,
        color: AppTheme.successColor,
      );
    } else if (_similarity > 0) {
      return const Icon(
        key: ValueKey('failed'),
        Icons.cancel_rounded,
        size: 52,
        color: AppTheme.errorColor,
      );
    } else {
      return Icon(
        key: const ValueKey('idle'),
        Icons.face_retouching_natural,
        size: 52,
        color: AppTheme.primaryColor.withValues(alpha: 0.5),
      );
    }
  }

  Widget _buildInstructions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline,
              size: 14,
              color: AppTheme.textSecondary.withValues(alpha: 0.6)),
          const SizedBox(width: 6),
          const Expanded(
            child: Text(
              'Keep your face centred and look straight at the camera',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
