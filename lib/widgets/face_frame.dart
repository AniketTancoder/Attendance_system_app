import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Face Frame Widget
/// Displays a glowing face detection frame overlay
class FaceFrame extends StatefulWidget {
  final double size;
  final bool isScanning;
  final Color? frameColor;
  final Color? glowColor;

  const FaceFrame({
    super.key,
    this.size = 300.0,
    this.isScanning = false,
    this.frameColor,
    this.glowColor,
  });

  @override
  State<FaceFrame> createState() => _FaceFrameState();
}

class _FaceFrameState extends State<FaceFrame>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  late Animation<double> _scanLineAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _glowAnimation = Tween<double>(
      begin: 0.4,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _scanLineAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    if (widget.isScanning) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(FaceFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isScanning && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isScanning && _controller.isAnimating) {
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
    final frameColor = widget.frameColor ?? AppTheme.accentColor;
    final glowColor = widget.glowColor ?? AppTheme.accentColor;

    return SizedBox(
      width: widget.size,
      height: widget.size * 1.3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow
          AnimatedBuilder(
            animation: _glowAnimation,
            builder: (context, child) {
              return Container(
                width: widget.size,
                height: widget.size * 1.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.size * 0.2),
                  boxShadow: [
                    BoxShadow(
                      color: glowColor.withValues(
                        alpha: _glowAnimation.value * 0.5,
                      ),
                      blurRadius: 30 * _glowAnimation.value,
                      spreadRadius: 5 * _glowAnimation.value,
                    ),
                  ],
                ),
              );
            },
          ),

          // Face frame with corners
          CustomPaint(
            size: Size(widget.size, widget.size * 1.3),
            painter: _FaceFramePainter(color: frameColor, strokeWidth: 4),
          ),

          // Scanning line animation
          if (widget.isScanning)
            AnimatedBuilder(
              animation: _scanLineAnimation,
              builder: (context, child) {
                return Positioned(
                  top:
                      widget.size * 0.1 +
                      (widget.size * 1.1 * _scanLineAnimation.value),
                  child: Container(
                    width: widget.size * 0.8,
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          frameColor,
                          frameColor,
                          Colors.transparent,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: frameColor.withValues(alpha: 0.8),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _FaceFramePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _FaceFramePainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final radius = size.width * 0.15;
    final cornerLength = size.width * 0.2;

    // Draw rounded rectangle frame with corner accents
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth,
        strokeWidth,
        size.width - strokeWidth * 2,
        size.height - strokeWidth * 2,
      ),
      Radius.circular(radius),
    );

    // Draw the frame path with corner emphasis
    final path = Path();

    // Top-left corner
    path.moveTo(0, cornerLength);
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(cornerLength, 0);

    // Top-right corner
    path.moveTo(size.width - cornerLength, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, cornerLength);

    // Bottom-right corner
    path.moveTo(size.width, size.height - cornerLength);
    path.lineTo(size.width, size.height - radius);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width - radius,
      size.height,
    );
    path.lineTo(size.width - cornerLength, size.height);

    // Bottom-left corner
    path.moveTo(cornerLength, size.height);
    path.lineTo(radius, size.height);
    path.quadraticBezierTo(0, size.height, 0, size.height - radius);
    path.lineTo(0, size.height - cornerLength);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Face Frame Overlay Widget
/// Shows face alignment guides for proper positioning
class FaceFrameOverlay extends StatelessWidget {
  final bool showGuides;
  final Color guideColor;

  const FaceFrameOverlay({
    super.key,
    this.showGuides = true,
    this.guideColor = Colors.white54,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FaceGuidePainter(
        showGuides: showGuides,
        guideColor: guideColor,
      ),
      size: Size.infinite,
    );
  }
}

class _FaceGuidePainter extends CustomPainter {
  final bool showGuides;
  final Color guideColor;

  _FaceGuidePainter({required this.showGuides, required this.guideColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (!showGuides) return;

    final paint = Paint()
      ..color = guideColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final faceWidth = size.width * 0.6;
    final faceHeight = faceWidth * 1.3;

    // Draw face outline guides
    final faceRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: faceWidth,
      height: faceHeight,
    );
    canvas.drawOval(faceRect, paint);

    // Draw eye guides
    final leftEyeX = centerX - faceWidth * 0.25;
    final rightEyeX = centerX + faceWidth * 0.25;
    final eyeY = centerY - faceHeight * 0.15;
    final eyeRadius = faceWidth * 0.08;

    canvas.drawCircle(Offset(leftEyeX, eyeY), eyeRadius, paint);
    canvas.drawCircle(Offset(rightEyeX, eyeY), eyeRadius, paint);

    // Draw nose guide
    final noseTop = centerY;
    final noseBottom = centerY + faceHeight * 0.2;
    canvas.drawLine(
      Offset(centerX, noseTop),
      Offset(centerX, noseBottom),
      paint,
    );

    // Draw mouth guide
    final mouthY = centerY + faceHeight * 0.35;
    final mouthWidth = faceWidth * 0.3;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(centerX, mouthY),
        width: mouthWidth,
        height: faceHeight * 0.1,
      ),
      0,
      3.14,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
