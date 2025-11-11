import 'package:flutter/material.dart';
import 'dart:math' as math;

// Helper class for generating a mock waveform (replace with real data if needed)
List<double> generateMockSamples({int count = 50}) {
  final random = math.Random();
  // Generate samples that look somewhat like audio data
  return List<double>.generate(count, (i) {
    // Basic sine curve with some randomness
    final base = math.sin(i / count * 2 * math.pi) * 0.5 + 0.5;
    final noise = random.nextDouble() * 0.5;
    return (base * 0.8 + noise * 0.2) * 100; // Scale for better visibility
  });
}

class WaveAnimation extends StatefulWidget {
  final double height;
  final Color completeColor; // Color for the completed part
  final Color incompleteColor; // Color for the uncompleted part
  final double speed;
  final double progress; // Progress (0.0 to 1.0)
  final List<double> samples; // Waveform data

  const WaveAnimation({
    super.key,
    this.height = 60,
    this.completeColor = const Color(0xFF6C63FF), // Lighter color for progress
    this.incompleteColor = const Color(0xFF555555), // Darker color for rest
    this.speed = 2.0, // Used for potential pulsing/animation
    this.progress = 0.0,
    // Using mock data for a standalone example. Replace this in a real app.
    List<double>? samples,
  }) : samples = samples ?? const [];

  @override
  State<WaveAnimation> createState() => _WaveAnimationState();
}

class _WaveAnimationState extends State<WaveAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // A simple controller for potential future pulsing animation on the bars
    _controller = AnimationController(
      duration: Duration(milliseconds: (2000 / widget.speed).round()),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Generate mock samples if none provided
    final samples = widget.samples.isEmpty ? generateMockSamples(count: 80) : widget.samples;
    
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: BarWaveformPainter(
              samples: samples,
              completeColor: widget.completeColor,
              incompleteColor: widget.incompleteColor,
              progress: widget.progress,
              animationValue: _controller.value,
              barWidth: 3,
              spacing: 2,
            ),
            size: Size(double.infinity, widget.height),
          );
        },
      ),
    );
  }
}

// The new painter based on bar-based structure
class BarWaveformPainter extends CustomPainter {
  final List<double> samples;
  final Color completeColor;
  final Color incompleteColor;
  final double progress;
  final double animationValue; // For potential animation effects
  final double barWidth;
  final double spacing;

  BarWaveformPainter({
    required this.samples,
    required this.completeColor,
    required this.incompleteColor,
    required this.progress,
    required this.animationValue,
    this.barWidth = 3,
    this.spacing = 2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;

    final completePaint = Paint()
      ..color = completeColor
      ..style = PaintingStyle.fill;

    final incompletePaint = Paint()
      ..color = incompleteColor
      ..style = PaintingStyle.fill;

    // 1. Normalize the samples
    final maxAmplitude = samples.reduce((max, value) => value > max ? value : max);
    final normalizedData = samples.map((s) => s / maxAmplitude).toList();

    // 2. Determine drawing parameters
    final barCount = normalizedData.length;
    final totalWidth = size.width;
    final effectiveBarWidth = barWidth;
    final effectiveSpacing = spacing;

    // Calculate the index where the progress ends
    final progressBarIndex = (barCount * progress).round();

    var x = 0.0;
    final centerY = size.height / 2;
    // Max height for the bars (e.g., 90% of the total height)
    final maxHeightFactor = 0.9; 

    // 3. Draw the bars
    for (var i = 0; i < barCount; i++) {
      if (x + effectiveBarWidth > totalWidth) break;

      // Use the normalized sample value
      final amplitude = normalizedData[i];

      // Calculate bar height. Add a slight pulsing effect with animationValue if desired.
      // (1.0 + animationValue * 0.1) creates a small pulse (optional)
      final barHeight = amplitude * size.height * maxHeightFactor; 

      final rect = Rect.fromLTWH(
        x,
        centerY - barHeight / 2,
        effectiveBarWidth,
        barHeight,
      );

      // Select the paint color based on the progress
      final paint = (i < progressBarIndex) ? completePaint : incompletePaint;

      canvas.drawRect(rect, paint);
      x += effectiveBarWidth + effectiveSpacing;
    }
  }

  @override
  bool shouldRepaint(BarWaveformPainter oldDelegate) {
    return oldDelegate.samples != samples ||
        oldDelegate.completeColor != completeColor ||
        oldDelegate.incompleteColor != incompleteColor ||
        oldDelegate.progress != progress ||
        oldDelegate.animationValue != animationValue;
  }
}
