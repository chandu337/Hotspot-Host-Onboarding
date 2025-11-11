import 'dart:math';
import 'package:flutter/material.dart';

class TopWaveProgress extends StatefulWidget {
  final double progress; // 0.0 to 1.0
  const TopWaveProgress({super.key, required this.progress});

  @override
  State<TopWaveProgress> createState() => _TopWaveProgressState();
}

class _TopWaveProgressState extends State<TopWaveProgress>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    
    _waveController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: widget.progress, end: widget.progress)
        .animate(CurvedAnimation(parent: _progressController, curve: Curves.easeInOutQuad));
  }

  @override
  void didUpdateWidget(TopWaveProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.progress != widget.progress) {
      _progressAnimation = Tween<double>(begin: _progressAnimation.value, end: widget.progress)
          .animate(CurvedAnimation(parent: _progressController, curve: Curves.easeInOutQuad));
      
      _progressController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final containerWidth = screenWidth * 0.4; // Reduced width to 40% of screen

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(
          height: 8, // Increased from 4 to 8
          width: containerWidth,
          child: AnimatedBuilder(
            animation: Listenable.merge([_waveController, _progressAnimation]),
            builder: (context, child) {
              return CustomPaint(
                painter: WaveProgressPainter(
                  phase: _waveController.value,
                  progress: _progressAnimation.value.clamp(0.0, 1.0),
                ),
                size: Size(containerWidth, 8),
              );
            },
          ),
        ),
      ),
    );
  }
}

class WaveProgressPainter extends CustomPainter {
  final double phase;
  final double progress;

  WaveProgressPainter({
    required this.phase,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const double waveAmplitude = 1.5;
    const double waveLength = 16.0;
    final double centerY = size.height / 2;
    final double progressWidth = size.width * progress;

    // Draw background grey wave (entire width)
    final Paint bgPaint = Paint()
      ..color = const Color(0xFF5A5A5A)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Path bgPath = Path();
    bgPath.moveTo(0, centerY);
    
    for (double x = 0; x <= size.width; x += 0.6) {
      final double y = centerY + sin((x / waveLength) * 2 * pi) * waveAmplitude;
      bgPath.lineTo(x, y);
    }
    
    canvas.drawPath(bgPath, bgPaint);

    // Draw blue progress wave (only up to progress point)
    if (progress > 0.01) {
      final Paint progressPaint = Paint()
        ..color = const Color(0xFF5B7FFF)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final Path progressPath = Path();
      progressPath.moveTo(0, centerY);
      
      for (double x = 0; x <= progressWidth; x += 0.6) {
        final double y = centerY + 
            sin(((x / waveLength) * 2 * pi) + (phase * 2 * pi)) * waveAmplitude;
        progressPath.lineTo(x, y);
      }
      
      canvas.drawPath(progressPath, progressPaint);
    }
  }

  @override
  bool shouldRepaint(WaveProgressPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.progress != progress;
  }
}


