import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../core/theme/app_theme.dart';
import 'video_progress_slider.dart';

class VideoPlayerCard extends StatefulWidget {
  final VideoPlayerController? videoController;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onDelete;

  const VideoPlayerCard({
    super.key,
    this.videoController,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onDelete,
  });

  @override
  State<VideoPlayerCard> createState() => _VideoPlayerCardState();
}

class _VideoPlayerCardState extends State<VideoPlayerCard> {
  bool _isInitializing = false;

  @override
  void initState() {
    super.initState();
    _checkInitialization();
  }

  @override
  void didUpdateWidget(VideoPlayerCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.videoController != oldWidget.videoController) {
      _checkInitialization();
    }
  }

  void _checkInitialization() {
    if (widget.videoController != null) {
      setState(() {
        _isInitializing = !widget.videoController!.value.isInitialized;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      child: Card(
        color: const Color(0xFF1A1A1A),
        child: Column(
          children: [
            if (widget.videoController != null && widget.videoController!.value.isInitialized)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: AspectRatio(
                  aspectRatio: widget.videoController!.value.aspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      VideoPlayer(widget.videoController!),
                      if (!widget.isPlaying)
                        Center(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow,
                              color: Colors.white,
                              size: 48,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              Container(
                color: const Color(0xFF2A2A2A),
                height: 200,
                child: _isInitializing
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: AppTheme.primaryBlue),
                            SizedBox(height: 16),
                            Text(
                              "Loading video...",
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      )
                    : const ListTile(
                        leading: Icon(Icons.videocam, color: Colors.white),
                        title: Text("Video recorded", style: TextStyle(color: Colors.white)),
                      ),
              ),
            if (widget.videoController != null && widget.videoController!.value.isInitialized)
              VideoProgressSlider(
                controller: widget.videoController,
              ),
            ListTile(
              leading: AnimatedIcon(
                icon: AnimatedIcons.play_pause,
                progress: AlwaysStoppedAnimation(widget.isPlaying ? 1.0 : 0.0),
                color: AppTheme.primaryBlue,
              ),
              title: const Text("Video recorded", style: TextStyle(color: Colors.white)),
              subtitle: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: widget.isPlaying
                    ? const Text("Playing...", style: TextStyle(color: Colors.white70))
                    : const Text("Tap to play", style: TextStyle(color: Colors.white70)),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: widget.onPlayPause,
                    icon: Icon(
                      widget.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}



