import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Animated Digital Clock Widget
/// Displays current time with smooth animation
class AnimatedClock extends StatefulWidget {
  final bool showDate;
  final double fontSize;
  final Color? textColor;

  const AnimatedClock({
    super.key,
    this.showDate = true,
    this.fontSize = 72.0,
    this.textColor,
  });

  @override
  State<AnimatedClock> createState() => _AnimatedClockState();
}

class _AnimatedClockState extends State<AnimatedClock> {
  late Timer _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime(int value) {
    return value.toString().padLeft(2, '0');
  }

  @override
  Widget build(BuildContext context) {
    final hour = _currentTime.hour;
    final minute = _currentTime.minute;
    final second = _currentTime.second;

    final timeString = '${_formatTime(hour)}:${_formatTime(minute)}:${_formatTime(second)}';
    
    final day = _currentTime.day;
    final month = _currentTime.month;
    final year = _currentTime.year;
    final dateString = '${_formatTime(day)}/${_formatTime(month)}/$year';

    final color = widget.textColor ?? AppTheme.textPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Time Display
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          child: Text(
            timeString,
            key: ValueKey<String>(timeString),
            style: TextStyle(
              fontSize: widget.fontSize,
              fontWeight: FontWeight.bold,
              color: color,
              fontFamily: 'monospace',
              letterSpacing: 4,
            ),
          ),
        ),
        
        if (widget.showDate) ...[
          const SizedBox(height: 8),
          // Date Display
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
            child: Text(
              dateString,
              key: ValueKey<String>(dateString),
              style: TextStyle(
                fontSize: widget.fontSize * 0.25,
                fontWeight: FontWeight.w500,
                color: color.withValues(alpha: 0.7),
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Analog Clock Widget with smooth animation
class AnalogClock extends StatefulWidget {
  final double size;
  final Color? primaryColor;
  final Color? secondaryColor;
  final Color? backgroundColor;

  const AnalogClock({
    super.key,
    this.size = 200.0,
    this.primaryColor,
    this.secondaryColor,
    this.backgroundColor,
  });

  @override
  State<AnalogClock> createState() => _AnalogClockState();
}

class _AnalogClockState extends State<AnalogClock> {
  late Timer _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.primaryColor ?? AppTheme.primaryColor;
    final secondaryColor = widget.secondaryColor ?? AppTheme.accentColor;
    final bgColor = widget.backgroundColor ?? Colors.white;

    final hour = _currentTime.hour % 12;
    final minute = _currentTime.minute;
    final second = _currentTime.second;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _AnalogClockPainter(
          hour: hour,
          minute: minute,
          second: second,
          primaryColor: primaryColor,
          secondaryColor: secondaryColor,
          backgroundColor: bgColor,
        ),
      ),
    );
  }
}

class _AnalogClockPainter extends CustomPainter {
  final int hour;
  final int minute;
  final int second;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;

  _AnalogClockPainter({
    required this.hour,
    required this.minute,
    required this.second,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
  });

  @override
  bool shouldRepaint(covariant _AnalogClockPainter oldDelegate) {
    return oldDelegate.hour != hour ||
        oldDelegate.minute != minute ||
        oldDelegate.second != second;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw clock face
    final facePaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, facePaint);

    // Draw outer ring
    final ringPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius - 2, ringPaint);

    // Draw hour markers
    final markerPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final outerPoint = Offset(
        center.dx + (radius - 10) * math.cos(angle),
        center.dy + (radius - 10) * math.sin(angle),
      );
      final innerPoint = Offset(
        center.dx + (radius - 20) * math.cos(angle),
        center.dy + (radius - 20) * math.sin(angle),
      );
      canvas.drawLine(innerPoint, outerPoint, markerPaint);
    }

    // Draw hour hand
    final hourAngle = (hour * 30 + minute * 0.5 - 90) * math.pi / 180;
    final hourHandPaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.5 * math.cos(hourAngle),
        center.dy + radius * 0.5 * math.sin(hourAngle),
      ),
      hourHandPaint,
    );

    // Draw minute hand
    final minuteAngle = (minute * 6 - 90) * math.pi / 180;
    final minuteHandPaint = Paint()
      ..color = secondaryColor
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.7 * math.cos(minuteAngle),
        center.dy + radius * 0.7 * math.sin(minuteAngle),
      ),
      minuteHandPaint,
    );

    // Draw second hand
    final secondAngle = (second * 6 - 90) * math.pi / 180;
    final secondHandPaint = Paint()
      ..color = AppTheme.errorColor
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + radius * 0.8 * math.cos(secondAngle),
        center.dy + radius * 0.8 * math.sin(secondAngle),
      ),
      secondHandPaint,
    );

    // Draw center dot
    final centerDotPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 6, centerDotPaint);
  }
}
