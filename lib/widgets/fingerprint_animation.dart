import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Fingerprint Animation Widget
/// Displays ripple and scanning animations for fingerprint verification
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
  late Animation<double> _pulseAnimation;
  late Animation<double> _scanAnimation;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for idle state
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    // Scan animation for scanning state
    _scanController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _scanController,
        curve: Curves.linear,
      ),
    );

    if (widget.isScanning) {
      _pulseController.repeat(reverse: true);
      _scanController.repeat();
    } else {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(FingerprintAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_scanController.isAnimating) {
      _scanController.repeat();
    } else if (!widget.isScanning && _scanController.isAnimating) {
      _scanController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _scanController.dispose();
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
          // Ripple circles
          ...List.generate(3, (index) {
            final delay = index * 0.3;
            return AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                final value = ((_pulseAnimation.value + delay) % 1.0);
                return Container(
                  width: widget.size * (0.5 + value * 0.5),
                  height: widget.size * (0.5 + value * 0.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: primaryColor.withValues(alpha: (1 - value) * 0.3),
                      width: 2,
                    ),
                  ),
                );
              },
            );
          }),

          // Fingerprint icon
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: widget.isScanning ? 1.0 : _pulseAnimation.value,
                child: Container(
                  width: widget.size * 0.5,
                  height: widget.size * 0.5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        primaryColor,
                        secondaryColor,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.fingerprint,
                    size: widget.size * 0.35,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ),

          // Scanning ring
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

class _ScanningRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ScanningRingPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw partial circle
    final sweepAngle = 3.14 * 0.75;
    final startAngle = -3.14 / 2 - sweepAngle / 2 + (progress * 3.14 * 2);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanningRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Circular Progress Indicator for Fingerprint Scanning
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
              // Background circle
              CircularProgressIndicator(
                value: 1.0,
                strokeWidth: widget.strokeWidth,
                valueColor: AlwaysStoppedAnimation<Color>(bgColor),
              ),
              // Progress circle
              CircularProgressIndicator(
                value: widget.progress > 0 ? widget.progress : _animation.value,
                strokeWidth: widget.strokeWidth,
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                backgroundColor: Colors.transparent,
              ),
              // Fingerprint icon in center
              Icon(
                Icons.fingerprint,
                size: widget.size * 0.4,
                color: progressColor,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Fingerprint Scanner Widget with ripple effects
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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    if (widget.isActive) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(FingerprintScanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isActive && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.isActive
                  ? AppTheme.accentColor.withValues(alpha: 0.1 + _controller.value * 0.1)
                  : Colors.grey.shade100,
              border: Border.all(
                color: widget.isActive
                    ? AppTheme.accentColor
                    : Colors.grey.shade300,
                width: 3,
              ),
              boxShadow: widget.isActive
                  ? [
                      BoxShadow(
                        color: AppTheme.accentColor.withValues(alpha: 0.3 * _controller.value),
                        blurRadius: 20 * _controller.value,
                        spreadRadius: 5 * _controller.value,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: Icon(
                Icons.fingerprint,
                size: widget.size * 0.5,
                color: widget.isActive ? AppTheme.accentColor : Colors.grey,
              ),
            ),
          );
        },
      ),
    );
  }
}
