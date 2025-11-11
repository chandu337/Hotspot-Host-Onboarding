import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotspot_host_onboarding/widgets/custom_textfields.dart';
import 'package:hotspot_host_onboarding/widgets/wave_animation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import 'package:camera/camera.dart';
import '../core/theme/app_theme.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/record_buttons.dart';
import '../widgets/audio_recorder_widget.dart';
import '../widgets/video_recorder_widget.dart';
import '../widgets/audio_player_card.dart';
import '../widgets/video_player_card.dart';
import '../services/recording_service.dart';

// Question model for better type safety
class OnboardingQuestion {
  final String title;
  final String subtitle;

  const OnboardingQuestion({
    required this.title,
    required this.subtitle,
  });
}

class OnboardingQuestionScreen extends ConsumerStatefulWidget {
  const OnboardingQuestionScreen({super.key});

  @override
  ConsumerState<OnboardingQuestionScreen> createState() =>
      _OnboardingQuestionScreenState();
}

class _OnboardingQuestionScreenState
    extends ConsumerState<OnboardingQuestionScreen> {
  // Constants
  static const List<OnboardingQuestion> _questions = [
    OnboardingQuestion(
      title: "Why do you want to host with us?",
      subtitle: "Tell us about your intent and what motivates you to create experiences.",
    ),
    OnboardingQuestion(
      title: "Who do you want to host with us?",
      subtitle: "Describe your ideal guests and the community you want to build.",
    ),
    OnboardingQuestion(
      title: "What do you want to host with us?",
      subtitle: "Share details about the experiences you'd like to create.",
    ),
  ];

  // State variables
  int _currentIndex = 0;
  RecordingService? _recordingService;
  final AudioPlayer _player = AudioPlayer();
  VideoPlayerController? _videoController;
  CameraController? _cameraController;
  
  // Recording state
  bool _isRecording = false;
  bool _isRecordingVideo = false;
  bool _isPlayingAudio = false;
  bool _isPlayingVideo = false;
  String? _currentRecordingPath;

  @override
  void initState() {
    super.initState();
    // Don't initialize recording service here - do it on demand
    
    // Listen to audio player state - this is CRITICAL for UI updates
    _player.playerStateStream.listen((state) {
      print("🎵 [STATE] Player state changed: playing=${state.playing}, processingState=${state.processingState}");
      
      if (mounted) {
        setState(() {
          _isPlayingAudio = state.playing;
          
          // When playback completes, also reset the state
          if (state.processingState == ProcessingState.completed && state.playing == false) {
            print("🎵 [STATE] Playback completed, resetting UI");
            _isPlayingAudio = false;
          }
          
          print("🎵 [STATE] Updated _isPlayingAudio to: $_isPlayingAudio");
        });
      }
    });
    
    // Also listen to position changes to detect when playback ends
    _player.positionStream.listen((position) {
      final duration = _player.duration;
      if (duration != null && position >= duration) {
        print("🎵 [POSITION] Playback reached end: position=$position, duration=$duration");
        if (mounted && _isPlayingAudio) {
          print("🎵 [POSITION] Stopping playback and resetting to beginning");
          // Stop playback immediately
          _player.pause();
          // Rewind to beginning for next play
          _player.seek(Duration.zero);
          
          if (mounted) {
            setState(() {
              _isPlayingAudio = false;
              print("🎵 [POSITION] Reset playing state at completion");
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _recordingService?.dispose();
    _player.dispose();
    _videoController?.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  // ============ Audio Recording Methods ============
  
  Future<void> _startAudioRecording() async {
    try {
      print("🎤 START AUDIO: Tapped audio record button");
      _recordingService ??= RecordingService();

      // Show the recording UI immediately so the user gets feedback
      if (mounted && !_isRecording) {
        print("🎤 START AUDIO: Setting _isRecording to true");
        setState(() => _isRecording = true);
      }

      // Kick off recording; if it fails we'll revert the UI and show error
      _currentRecordingPath = await _recordingService!.startAudioRecording();
      print("🎤 START AUDIO: Recording path: $_currentRecordingPath");

      if (_currentRecordingPath == null) {
        print("🎤 START AUDIO: Path is null, reverting state");
        if (mounted) setState(() => _isRecording = false);
        _showError("Microphone permission is required to record audio");
      } else {
        print("🎤 START AUDIO: Successfully recording! _isRecording=$_isRecording");
      }
    } catch (e) {
      print("🎤 START AUDIO ERROR: $e");
      if (mounted) setState(() => _isRecording = false);
      _showError("Error starting recording: $e");
    }
  }

  Future<void> _stopAudioRecording() async {
    if (_recordingService == null) {
      print("🎙️ [STOP] ERROR: Recording service is null");
      return;
    }
    
    try {
      print("🎙️ [STOP] Stopping audio recording...");
      print("🎙️ [STOP] Current recording path: $_currentRecordingPath");
      
      // Stop the recording
      final path = await _recordingService!.stopAudioRecording();
      print("🎙️ [STOP] Stopped audio recording, returned path: $path");
      
      // Use the path from the recording service OR the stored current path
      final finalPath = path ?? _currentRecordingPath;
      print("🎙️ [STOP] Final path to save: $finalPath");
      
      if (finalPath != null && finalPath.isNotEmpty) {
        print("🎙️ [STOP] Path is valid, updating provider...");
        // Update provider FIRST before setState to ensure watcher sees it
        ref.read(recordedAudioProvider.notifier).state = finalPath;
        print("🎙️ [STOP] Provider updated with path: $finalPath");
      } else {
        print("🎙️ [STOP] ERROR: Path is null or empty!");
      }
      
      // NOW update UI state to hide recorder
      if (mounted) {
        setState(() {
          _isRecording = false;
          _currentRecordingPath = null;
        });
        print("🎙️ [STOP] UI state updated, _isRecording=false");
      }
    } catch (e) {
      print("🎙️ [STOP] ERROR: $e");
      if (mounted) {
        setState(() {
          _isRecording = false;
          _currentRecordingPath = null;
        });
      }
      _showError("Error stopping recording: $e");
    }
  }

  Future<void> _cancelRecording() async {
    if (_recordingService == null) return;
    
    await _recordingService!.cancelAudioRecording(_currentRecordingPath);
    setState(() {
      _isRecording = false;
      _currentRecordingPath = null;
    });
  }

  Future<void> _deleteAudio() async {
    try {
      print("🗑️ [DELETE] Attempting to delete audio");
      
      final audioPath = ref.read(recordedAudioProvider);
      print("🗑️ [DELETE] Audio path: $audioPath");
      
      if (audioPath == null) {
        print("🗑️ [DELETE] No audio path, returning");
        _showError("No audio to delete");
        return;
      }
      
      // Stop playback if currently playing
      if (_isPlayingAudio) {
        print("🗑️ [DELETE] Audio is playing, stopping playback");
        await _player.pause();
        await _player.seek(Duration.zero);
        if (mounted) {
          setState(() => _isPlayingAudio = false);
        }
      }
      
      // Delete the file
      if (_recordingService != null) {
        print("🗑️ [DELETE] Deleting file from recording service");
        await _recordingService!.deleteFile(audioPath);
        print("🗑️ [DELETE] File deleted successfully");
      }
      
      // Update provider to remove audio reference
      print("🗑️ [DELETE] Updating provider to clear audio");
      ref.read(recordedAudioProvider.notifier).state = null;
      
      print("🗑️ [DELETE] Audio deletion complete");
      if (mounted) {
        setState(() {}); // Rebuild to show updated UI
      }
    } catch (e) {
      print("🗑️ [DELETE] ERROR: $e");
      _showError("Error deleting audio: $e");
    }
  }

  Future<void> _playAudio() async {
    try {
      final path = ref.read(recordedAudioProvider);
      print("🎵 [PLAY] Audio path from provider: $path");
      print("🎵 [PLAY] Current playing state: $_isPlayingAudio");
      
      if (path == null) {
        print("🎵 [PLAY] ERROR: No audio path in provider");
        _showError("No audio recorded");
        return;
      }
      
      final file = File(path);
      if (!file.existsSync()) {
        print("🎵 [PLAY] ERROR: Audio file does not exist at: $path");
        _showError("Audio file not found");
        return;
      }
      
      print("🎵 [PLAY] File exists, size: ${await file.length()} bytes");
      
      if (_isPlayingAudio) {
        print("🎵 [PLAY] Currently playing, pausing...");
        await _player.pause();
        print("🎵 [PLAY] Paused successfully");
      } else {
        print("🎵 [PLAY] Not playing, starting playback from file: $path");
        try {
          // Ensure looping is disabled
          await _player.setLoopMode(LoopMode.off);
          
          // Set file path first
          await _player.setFilePath(path);
          print("🎵 [PLAY] File path set successfully");
          
          // Start playback
          await _player.play();
          print("🎵 [PLAY] Play command sent successfully");
          
          // The listener will update the state automatically
          // But add a small delay to ensure the state is updated before checking
          await Future.delayed(const Duration(milliseconds: 50));
        } catch (e) {
          print("🎵 [PLAY] ERROR during playback setup: $e");
          // Revert state if playback failed
          if (mounted) {
            setState(() => _isPlayingAudio = false);
          }
          rethrow;
        }
      }
    } catch (e) {
      print("🎵 [PLAY] ERROR: $e");
      _showError("Error playing audio: $e");
    }
  }

  // ============ Video Recording Methods ============
  
  Future<void> _startVideoRecording() async {
    try {
      _recordingService ??= RecordingService();
      
      _cameraController = await _recordingService!.initializeCamera();
      await _recordingService!.startVideoRecording(_cameraController!);
      
      if (mounted) {
        setState(() => _isRecordingVideo = true);
      }
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _stopVideoRecording() async {
    if (_cameraController == null || !_cameraController!.value.isRecordingVideo) return;
    
    try {
      final path = await _recordingService!.stopVideoRecording(_cameraController!);
      await _cameraController!.dispose();
      _cameraController = null;

      if (path != null && path.isNotEmpty) {
        ref.read(recordedVideoProvider.notifier).state = path;
      }
      
      if (mounted) {
        setState(() => _isRecordingVideo = false);
      }
    } catch (e) {
      _showError("Error stopping video recording: $e");
      await _cameraController?.dispose();
      _cameraController = null;
      
      if (mounted) {
        setState(() => _isRecordingVideo = false);
      }
    }
  }

  Future<void> _deleteVideo() async {
    try {
      print("🗑️ [DELETE VIDEO] Attempting to delete video");
      
      final videoPath = ref.read(recordedVideoProvider);
      print("🗑️ [DELETE VIDEO] Video path: $videoPath");
      
      if (videoPath == null) {
        print("🗑️ [DELETE VIDEO] No video path, returning");
        _showError("No video to delete");
        return;
      }
      
      // Stop playback if currently playing
      if (_isPlayingVideo) {
        print("🗑️ [DELETE VIDEO] Video is playing, stopping playback");
        await _videoController?.pause();
        if (mounted) {
          setState(() => _isPlayingVideo = false);
        }
      }
      
      // Dispose controller
      print("🗑️ [DELETE VIDEO] Disposing video controller");
      await _videoController?.dispose();
      _videoController = null;
      
      // Delete the file
      if (_recordingService != null) {
        print("🗑️ [DELETE VIDEO] Deleting file from recording service");
        await _recordingService!.deleteFile(videoPath);
        print("🗑️ [DELETE VIDEO] File deleted successfully");
      }
      
      // Update provider to remove video reference
      print("🗑️ [DELETE VIDEO] Updating provider to clear video");
      ref.read(recordedVideoProvider.notifier).state = null;
      
      print("🗑️ [DELETE VIDEO] Video deletion complete");
      if (mounted) {
        setState(() {}); // Rebuild to show updated UI
      }
    } catch (e) {
      print("🗑️ [DELETE VIDEO] ERROR: $e");
      _showError("Error deleting video: $e");
    }
  }

  Future<void> _playVideo() async {
    try {
      final videoPath = ref.read(recordedVideoProvider);
      if (videoPath == null || !File(videoPath).existsSync()) return;

      if (_videoController != null) {
        if (_isPlayingVideo) {
          await _videoController!.pause();
          setState(() => _isPlayingVideo = false);
        } else {
          await _videoController!.play();
          setState(() => _isPlayingVideo = true);
        }
        return;
      }

      // Initialize video controller
      _videoController = VideoPlayerController.file(File(videoPath));
      await _videoController!.initialize();
      await _videoController!.play();
      setState(() => _isPlayingVideo = true);
      
      // Listen for completion
      _videoController!.addListener(_videoPlayerListener);
    } catch (e) {
      _showError("Error playing video: $e");
    }
  }

  void _videoPlayerListener() {
    if (_videoController == null || !_videoController!.value.isPlaying) {
      final duration = _videoController?.value.duration ?? Duration.zero;
      final position = _videoController?.value.position ?? Duration.zero;
      
      // Check if video completed (within 500ms tolerance)
      if (duration.inMilliseconds > 0 &&
          (duration.inMilliseconds - position.inMilliseconds).abs() < 500) {
        setState(() => _isPlayingVideo = false);
      }
    }
  }

  // ============ Utility Methods ============
  
  void _showError(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(onboardingAnswersProvider);
    final audio = ref.watch(recordedAudioProvider);
    final video = ref.watch(recordedVideoProvider);
    final hasMedia = audio != null || video != null;
    final currentAnswer = answers.length > _currentIndex ? answers[_currentIndex] : "";
    final hasAnswer = currentAnswer.trim().isNotEmpty;
    final width = MediaQuery.of(context).size.width;
    final currentQuestion = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuestionHeader(currentQuestion),
                    const SizedBox(height: 28),
                    _buildAnswerTextField(currentAnswer, answers),
                    const SizedBox(height: 24),
                    _buildRecordingSection(hasMedia, width, audio, video),
                    // Add spacing for the bottom if there's media
                    if (hasMedia)
                      const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            // Navigation section at the bottom
            Container(
              decoration: BoxDecoration(
                color: AppTheme.darkBackground,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: _buildNavigationButton(hasAnswer),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    // Calculate progress based on answered questions
    final answers = ref.watch(onboardingAnswersProvider);
    int answeredCount = 0;
    for (int i = 0; i <= _currentIndex && i < answers.length; i++) {
      if (answers[i].trim().isNotEmpty) {
        answeredCount++;
      }
    }
    final progress = answeredCount / _questions.length;
    
    return AppBar(
      backgroundColor: AppTheme.darkBackground,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(30),
        child: WaveAnimation(
          height: 30,
          color1: const Color(0xFF6C63FF),
          color2: const Color(0xFF9B95FF),
          speed: 1.5,
          progress: progress,
        ),
      ),
    );
  }

  Widget _buildQuestionHeader(OnboardingQuestion question) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "0${_currentIndex + 1}",
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          question.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.25,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          question.subtitle,
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 15,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildAnswerTextField(String currentAnswer, List<String> answers) {
    return CustomTextField(
      hint: "Type your answer...",
      maxLength: 600,
      maxLines: 6,
      initialValue: currentAnswer,
      onChanged: (val) => _updateAnswer(val, answers),
    );
  }

  void _updateAnswer(String value, List<String> answers) {
    final updated = List<String>.from(answers);
    if (updated.length <= _currentIndex) {
      while (updated.length < _currentIndex) {
        updated.add("");
      }
      updated.add(value);
    } else {
      updated[_currentIndex] = value;
    }
    ref.read(onboardingAnswersProvider.notifier).state = updated;
  }

  Widget _buildRecordingSection(bool hasMedia, double width, String? audio, String? video) {
    print("🎤 BUILD RECORDING SECTION: _isRecording=$_isRecording, hasMedia=$hasMedia, _recordingService=${_recordingService != null}");
    
    // Show audio recorder with waveform
    if (_isRecording && _recordingService != null) {
      print("🎤 SHOWING AUDIO RECORDER WIDGET");
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        child: AudioRecorderWidget(
          recorderController: _recordingService!.waveformController,
          onStop: _stopAudioRecording,
          onCancel: _cancelRecording,
        ),
      );
    }
    
    // Show video recorder
    if (_isRecordingVideo && _cameraController != null) {
      print("🎤 SHOWING VIDEO RECORDER WIDGET");
      return VideoRecorderWidget(
        cameraController: _cameraController!,
        isRecording: _isRecordingVideo,
        onStop: _stopVideoRecording,
        width: width,
      );
    }
    
    // Show record buttons if no media is recorded
    if (!hasMedia) {
      print("🎤 SHOWING RECORD BUTTONS - hasAudio: ${audio != null}, hasVideo: ${video != null}");
      return Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 24),
        width: double.maxFinite,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            RecordButtons(
              hasAudio: audio != null,
              hasVideo: video != null,
              onAudioTap: _startAudioRecording,
              onVideoTap: _startVideoRecording,
            ),
          ],
        ),
      );
    }

    // Show recorded audio/video players with delete options - normal vertical layout
    print("🎤 SHOWING RECORDED MEDIA PLAYERS");
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (audio != null)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            child: AudioPlayerCard(
              isPlaying: _isPlayingAudio,
              onPlayPause: _playAudio,
              onDelete: _deleteAudio,
              audioPlayer: _player,
            ),
          ),
        if (audio != null && video != null)
          const SizedBox(height: 12),
        if (video != null)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            child: VideoPlayerCard(
              videoController: _videoController,
              isPlaying: _isPlayingVideo,
              onPlayPause: _playVideo,
              onDelete: _deleteVideo,
            ),
          ),
      ],
    );
  }

  Widget _buildNavigationButton(bool hasAnswer) {
    return SafeArea(
      top: false,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: hasAnswer ? _handleNext : null,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: AppTheme.primaryBlue,
            disabledBackgroundColor: Colors.grey.shade800,
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _currentIndex < _questions.length - 1 ? "Next" : "Finish",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: hasAnswer ? Colors.white : Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                _currentIndex < _questions.length - 1
                    ? Icons.arrow_forward_rounded
                    : Icons.check_rounded,
                size: 20,
                color: hasAnswer ? Colors.white : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleNext() {
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
      _resetMediaForNewQuestion();
    } else {
      _completeOnboarding();
    }
  }

  void _resetMediaForNewQuestion() {
    ref.read(recordedAudioProvider.notifier).state = null;
    ref.read(recordedVideoProvider.notifier).state = null;
  }

  void _completeOnboarding() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text(
              "🎉 Onboarding Complete!",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryBlue,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
    
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.popUntil(context, (route) => route.isFirst);
      }
    });
  }
}
