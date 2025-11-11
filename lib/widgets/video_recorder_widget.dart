import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class VideoRecorderWidget extends StatefulWidget {
  final CameraController cameraController;
  final bool isRecording;
  final VoidCallback onStop;
  final double width;

  const VideoRecorderWidget({
    super.key,
    required this.cameraController,
    required this.isRecording,
    required this.onStop,
    required this.width,
  });

  @override
  State<VideoRecorderWidget> createState() => _VideoRecorderWidgetState();
}

class _VideoRecorderWidgetState extends State<VideoRecorderWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _recordingIndicatorController;

  @override
  void initState() {
    super.initState();
    _recordingIndicatorController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    if (widget.isRecording) {
      _recordingIndicatorController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(VideoRecorderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording && !_recordingIndicatorController.isAnimating) {
      _recordingIndicatorController.repeat();
    } else if (!widget.isRecording && _recordingIndicatorController.isAnimating) {
      _recordingIndicatorController.stop();
    }
  }

  @override
  void dispose() {
    _recordingIndicatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if camera controller is initialized and not recording
    // Return early if not recording to prevent showing disposed controller
    if (!widget.isRecording) {
      return const SizedBox.shrink();
    }
    
    // Additional safety check for controller state
    try {
      if (!widget.cameraController.value.isInitialized) {
        return const SizedBox.shrink();
      }
    } catch (_) {
      return const SizedBox.shrink();
    }

    return AnimatedOpacity(
      opacity: widget.isRecording ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 400),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          return Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Opacity(
              opacity: value,
              child: child,
            ),
          );
        },
        child: Column(
          children: [
            // Recording status bar with indicator light
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.3),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  // Animated recording indicator light
                  ScaleTransition(
                    scale: Tween(begin: 0.9, end: 1.2).animate(
                      CurvedAnimation(
                        parent: _recordingIndicatorController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: 0.8),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Recording Video...",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Video preview with styled border
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.4),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.red.withValues(alpha: 0.2),
                    blurRadius: 12,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: widget.width * 0.9,
                  height: widget.width * 0.7,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Safely show camera preview only if controller is initialized
                      if (widget.cameraController.value.isInitialized)
                        CameraPreview(widget.cameraController)
                      else
                        Container(
                          color: Colors.black,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      // Recording indicator in corner
                      Positioned(
                        top: 16,
                        right: 16,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withValues(alpha: 0.8),
                                blurRadius: 12,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(6),
                          child: const SizedBox(
                            width: 6,
                            height: 6,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Control buttons with improved styling
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Stop Recording button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onStop,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: const Icon(Icons.stop, size: 18),
                    label: const Text(
                      "Stop Recording",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

