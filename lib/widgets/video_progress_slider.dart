import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../core/theme/app_theme.dart';

class VideoProgressSlider extends StatefulWidget {
  final VideoPlayerController? controller;
  final VoidCallback? onSeek;

  const VideoProgressSlider({
    super.key,
    this.controller,
    this.onSeek,
  });

  @override
  State<VideoProgressSlider> createState() => _VideoProgressSliderState();
}

class _VideoProgressSliderState extends State<VideoProgressSlider> {
  bool _isDragging = false;
  late Duration _dragPosition;

  @override
  void initState() {
    super.initState();
    _dragPosition = Duration.zero;
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    if (widget.controller == null || !widget.controller!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<Duration>(
      stream: _createPositionStream(),
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = widget.controller!.value.duration;

        return Column(
          children: [
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 4.0,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 8.0,
                  elevation: 2.0,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 12.0,
                ),
              ),
              child: Slider(
                value: _isDragging
                    ? _dragPosition.inMilliseconds.toDouble()
                    : position.inMilliseconds.toDouble(),
                min: 0,
                max: duration.inMilliseconds.toDouble(),
                activeColor: AppTheme.primaryBlue,
                inactiveColor: Colors.grey[700],
                onChanged: (value) {
                  setState(() {
                    _isDragging = true;
                    _dragPosition = Duration(milliseconds: value.toInt());
                  });
                },
                onChangeEnd: (value) {
                  final seekPosition = Duration(milliseconds: value.toInt());
                  widget.controller!.seekTo(seekPosition);
                  setState(() {
                    _isDragging = false;
                  });
                  widget.onSeek?.call();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDuration(
                      _isDragging ? _dragPosition : position,
                    ),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    _formatDuration(duration),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Stream<Duration> _createPositionStream() {
    final controller = widget.controller;
    if (controller == null) {
      return Stream.empty();
    }

    return Stream.periodic(const Duration(milliseconds: 500), (_) {
      return controller.value.position;
    });
  }
}
