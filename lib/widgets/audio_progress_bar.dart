import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../core/theme/app_theme.dart';

class AudioProgressBar extends StatefulWidget {
  final AudioPlayer audioPlayer;
  final VoidCallback? onSeek;

  const AudioProgressBar({
    super.key,
    required this.audioPlayer,
    this.onSeek,
  });

  @override
  State<AudioProgressBar> createState() => _AudioProgressBarState();
}

class _AudioProgressBarState extends State<AudioProgressBar> {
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
    return StreamBuilder<Duration?>(
      stream: widget.audioPlayer.durationStream,
      builder: (context, durationSnapshot) {
        final duration = durationSnapshot.data ?? Duration.zero;

        return StreamBuilder<Duration>(
          stream: widget.audioPlayer.positionStream,
          builder: (context, positionSnapshot) {
            final position = positionSnapshot.data ?? Duration.zero;
            
            // Ensure max is always >= current value, with proper handling at completion
            final durationMs = duration.inMilliseconds.toDouble();
            final positionMs = position.inMilliseconds.toDouble();
            
            // Use duration as max, but ensure it's at least the current position
            // Add small buffer to allow slider to reach the end properly
            final maxValue = durationMs > 0 ? durationMs : (positionMs + 1000);
            
            // Debug logging
            if (positionMs > 0 && positionMs % 1000 < 100) { // Log roughly every second
              print("🎵 [PROGRESS] Duration: ${_formatDuration(duration)}, Position: ${_formatDuration(position)}, Max: $maxValue");
            }

            return Column(
              children: [
                SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 6.0,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 10.0,
                      elevation: 2.0,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14.0,
                    ),
                    activeTrackColor: AppTheme.primaryBlue,
                    inactiveTrackColor: Colors.grey.shade800,
                    thumbColor: AppTheme.primaryBlue,
                  ),
                  child: Slider(
                    value: _isDragging
                        ? _dragPosition.inMilliseconds.toDouble()
                        : positionMs,
                    min: 0,
                    max: maxValue,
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
                      widget.audioPlayer.seek(seekPosition);
                      setState(() {
                        _isDragging = false;
                      });
                      widget.onSeek?.call();
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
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
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        _formatDuration(duration),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
