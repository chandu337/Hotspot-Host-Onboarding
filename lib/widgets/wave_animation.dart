import 'package:flutter/material.dart';
import 'dart:math' as math;

class WaveAnimation extends StatefulWidget {
  final double height;
  final Color color1;
  final Color color2;
  final double speed;
  final double progress; // Add progress parameter (0.0 to 1.0)

  const WaveAnimation({
    super.key,
    this.height = 60,
    this.color1 = const Color(0xFF6C63FF),
    this.color2 = const Color(0xFF9B95FF),
    this.speed = 2.0,
    this.progress = 0.0,
  });

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: (3000 / widget.speed).round()),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: WavePainter(
              animationValue: _controller.value,
              color1: widget.color1,
              color2: widget.color2,
              progress: widget.progress,
            ),
            size: Size(double.infinity, widget.height),
          );
        },
      ),
    );
  }
}

class WavePainter extends CustomPainter {
  final double animationValue;
  final Color color1;
  final Color color2;
  final double progress;

  WavePainter({
    required this.animationValue,
    required this.color1,
    required this.color2,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate fill height based on progress (min 30%, max 100%)
    final fillPercentage = 0.3 + (progress * 0.7);
    
    final paint1 = Paint()
      ..color = color1.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final paint2 = Paint()
      ..color = color2.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    // Draw first wave (very thin)
    _drawWave(canvas, size, paint1, animationValue, 0.4, 12, fillPercentage);
    
    // Draw second wave (offset and thin)
    _drawWave(canvas, size, paint2, animationValue + 0.5, 0.5, 15, fillPercentage);
  }

  void _drawWave(Canvas canvas, Size size, Paint paint, double phase,
      double amplitude, double frequency, double fillPercentage) {
    final path = Path();
    final baseHeight = size.height * fillPercentage;
    
    path.moveTo(0, size.height);
    path.lineTo(0, baseHeight);
    
    for (double x = 0; x <= size.width; x++) {
      final y = baseHeight +
          math.sin((x / size.width * frequency + phase * 2 * math.pi)) *
              amplitude;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
           oldDelegate.progress != progress;
  }
}
