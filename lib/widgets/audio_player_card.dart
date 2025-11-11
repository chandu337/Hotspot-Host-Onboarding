import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../core/theme/app_theme.dart';
import 'audio_progress_bar.dart';

class AudioPlayerCard extends StatefulWidget {
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onDelete;
  final AudioPlayer audioPlayer;

  const AudioPlayerCard({
    super.key,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onDelete,
    required this.audioPlayer,
  });

  @override
  State<AudioPlayerCard> createState() => _AudioPlayerCardState();
}

class _AudioPlayerCardState extends State<AudioPlayerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;

  @override
  void initState() {
    super.initState();
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(AudioPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _iconController.forward();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _iconController.reverse();
    }
  }

  @override
  void dispose() {
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.isPlaying
              ? AppTheme.primaryBlue.withValues(alpha: 0.6)
              : Colors.grey.shade700,
          width: 2,
        ),
        boxShadow: widget.isPlaying
            ? [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                  blurRadius: 16,
                  spreadRadius: 2,
                )
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                )
              ],
      ),
      child: Card(
        color: const Color(0xFF1A1A1A),
        margin: EdgeInsets.zero,
        elevation: 0,
        child: Column(
          children: [
            // Title Section with Play/Pause and Delete
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
              child: Row(
                children: [
                  // Icon
                  AnimatedIcon(
                    icon: AnimatedIcons.play_pause,
                    progress: _iconController,
                    color: AppTheme.primaryBlue,
                    size: 28,
                  ),
                  const SizedBox(width: 14),
                  // Title and Status
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Audio Recorded",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, animation) {
                            return FadeTransition(opacity: animation, child: child);
                          },
                          child: widget.isPlaying
                              ? const Text(
                                  "Playing...",
                                  key: ValueKey("playing"),
                                  style: TextStyle(
                                    color: AppTheme.primaryBlue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              : const Text(
                                  "Tap to play",
                                  key: ValueKey("paused"),
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Action Buttons
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.isPlaying
                          ? AppTheme.primaryBlue.withValues(alpha: 0.15)
                          : Colors.transparent,
                      border: Border.all(
                        color: widget.isPlaying
                            ? AppTheme.primaryBlue
                            : Colors.grey.shade600,
                        width: 2,
                      ),
                    ),
                    child: IconButton(
                      onPressed: widget.onPlayPause,
                      icon: Icon(
                        widget.isPlaying ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.primaryBlue,
                        size: 20,
                      ),
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.6),
                        width: 2,
                      ),
                    ),
                    child: IconButton(
                      onPressed: widget.onDelete,
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 20,
                      ),
                      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ),
            // Progress Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: AudioProgressBar(
                audioPlayer: widget.audioPlayer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


