import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// Hardcoded fingerprint icon — MaterialIcons 0xe287
const IconData _kFingerprintIcon = IconData(0xe287, fontFamily: 'MaterialIcons');

// ── FingerprintAnimation ─────────────────────────────────────────────────────

class FingerprintAnimation extends StatefulWidget {
  final double size;
  final bool isScanning;
  final Color? primaryColor;
  final Color? secondaryColor;

  const FingerprintAnimation({
    super.key,
    this.size = 200.0,
    this.isScanning = false,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  State<FingerprintAnimation> createState() => _FingerprintAnimationState();
}

class _FingerprintAnimationState extends State<FingerprintAnimation>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _scanController;
  late AnimationController _rippleController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scanAnimation;
  late Animation<double> _rippleAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.93, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _scanController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.linear),
    );

    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    _pulseController.repeat(reverse: true);
    _rippleController.repeat();

    if (widget.isScanning) {
      _scanController.repeat();
    }
  }

  @override
  void didUpdateWidget(FingerprintAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_scanController.isAnimating) {
      _scanController.repeat();
    } else if (!widget.isScanning && _scanController.isAnimating) {
      _scanController.stop();
      _scanController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.primaryColor ?? AppTheme.primaryColor;
    final secondaryColor = widget.secondaryColor ?? AppTheme.accentColor;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Staggered ripple rings
          ...List.generate(3, (index) {
            return AnimatedBuilder(
              animation: _rippleAnimation,
              builder: (context, child) {
                final offset = index / 3.0;
                final value = (_rippleAnimation.value + offset) % 1.0;
                return Opacity(
                  opacity: ((1.0 - value) * 0.35).clamp(0.0, 1.0),
                  child: Container(
                    width: widget.size * (0.45 + value * 0.55),
                    height: widget.size * (0.45 + value * 0.55),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor, width: 1.5),
                    ),
                  ),
                );
              },
            );
          }),

          // Glowing circle background
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: widget.isScanning ? 1.0 : _pulseAnimation.value,
                child: Container(
                  width: widget.size * 0.62,
                  height: widget.size * 0.62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primaryColor.withValues(alpha: 0.18),
                        secondaryColor.withValues(alpha: 0.08),
                      ],
                    ),
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.35),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: 0.28),
                        blurRadius: 18,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Fingerprint icon — hardcoded 0xe287
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: widget.isScanning ? 1.0 : _pulseAnimation.value,
                child: Icon(
                  _kFingerprintIcon,
                  size: widget.size * 0.48,
                  color: primaryColor,
                ),
              );
            },
          ),

          // Scan line sweep
          if (widget.isScanning)
            ClipOval(
              child: SizedBox(
                width: widget.size * 0.62,
                height: widget.size * 0.62,
                child: AnimatedBuilder(
                  animation: _scanAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _ScanLinePainter(
                        progress: _scanAnimation.value,
                        color: secondaryColor,
                      ),
                    );
                  },
                ),
              ),
            ),

          // Spinning arc ring
          if (widget.isScanning)
            AnimatedBuilder(
              animation: _scanAnimation,
              builder: (context, child) {
                return CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _ScanningRingPainter(
                    progress: _scanAnimation.value,
                    color: secondaryColor,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

// ── Scan line painter ────────────────────────────────────────────────────────

class _ScanLinePainter extends CustomPainter {
  final double progress;
  final Color color;

  _ScanLinePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.75),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, y - 4, size.width, 8));
    canvas.drawRect(Rect.fromLTWH(0, y - 3, size.width, 6), paint);
  }

  @override
  bool shouldRepaint(covariant _ScanLinePainter old) =>
      old.progress != progress;
}

// ── Spinning arc painter ─────────────────────────────────────────────────────

class _ScanningRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ScanningRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const sweepAngle = math.pi * 0.75;
    final startAngle =
        -math.pi / 2 - sweepAngle / 2 + (progress * math.pi * 2);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanningRingPainter old) =>
      old.progress != progress;
}

// ── FingerprintProgressIndicator ─────────────────────────────────────────────

class FingerprintProgressIndicator extends StatefulWidget {
  final double size;
  final double progress;
  final Color? progressColor;
  final Color? backgroundColor;
  final double strokeWidth;

  const FingerprintProgressIndicator({
    super.key,
    this.size = 200.0,
    this.progress = 0.0,
    this.progressColor,
    this.backgroundColor,
    this.strokeWidth = 8.0,
  });

  @override
  State<FingerprintProgressIndicator> createState() =>
      _FingerprintProgressIndicatorState();
}

class _FingerprintProgressIndicatorState
    extends State<FingerprintProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progressColor = widget.progressColor ?? AppTheme.accentColor;
    final bgColor = widget.backgroundColor ?? Colors.grey.shade300;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Background ring
              CircularProgressIndicator(
                value: 1.0,
                strokeWidth: widget.strokeWidth,
                valueColor: AlwaysStoppedAnimation<Color>(bgColor),
              ),
              // Progress ring
              CircularProgressIndicator(
                value: widget.progress > 0
                    ? widget.progress
                    : _animation.value,
                strokeWidth: widget.strokeWidth,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                backgroundColor: Colors.transparent,
              ),
              // Hardcoded fingerprint icon 0xe287
              Icon(
                _kFingerprintIcon,
                size: widget.size * 0.45,
                color: progressColor,
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── FingerprintScanner ───────────────────────────────────────────────────────

class FingerprintScanner extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onTap;
  final double size;

  const FingerprintScanner({
    super.key,
    this.isActive = false,
    this.onTap,
    this.size = 150.0,
  });

  @override
  State<FingerprintScanner> createState() => _FingerprintScannerState();
}

class _FingerprintScannerState extends State<FingerprintScanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    if (widget.isActive) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(FingerprintScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = AppTheme.accentColor;

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: widget.isActive ? _scaleAnimation.value : 1.0,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.isActive
                    ? activeColor.withValues(
                        alpha: 0.08 + _controller.value * 0.08,
                      )
                    : Colors.grey.shade100,
                border: Border.all(
                  color: widget.isActive ? activeColor : Colors.grey.shade300,
                  width: 2.5,
                ),
                boxShadow: widget.isActive
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(
                            alpha: 0.25 * _controller.value,
                          ),
                          blurRadius: 18 * _controller.value,
                          spreadRadius: 4 * _controller.value,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                // Hardcoded fingerprint icon 0xe287
                child: Icon(
                  _kFingerprintIcon,
                  size: widget.size * 0.52,
                  color: widget.isActive ? activeColor : Colors.grey.shade400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}