import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotspot_host_onboarding/widgets/custom_textfields.dart';
import 'package:hotspot_host_onboarding/widgets/top_wave_progress.dart';
import 'package:hotspot_host_onboarding/widgets/background_image.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import 'package:camera/camera.dart';
import '../core/theme/app_theme.dart';
import '../providers/onboarding_providers.dart';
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
    extends ConsumerState<OnboardingQuestionScreen>
    with TickerProviderStateMixin {
  // Constants
  static const List<OnboardingQuestion> _questions = [
    OnboardingQuestion(
      title: "Why do you want to host with us?",
      subtitle: "Tell us about your intent and what motivates you to create experiences.",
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

  // Animation controller for button width
  late AnimationController _buttonWidthController;
  late Animation<double> _buttonWidthAnimation;

  @override
  void initState() {
    super.initState();
    _setupAudioPlayerListeners();
    _initializeButtonAnimation();
  }

  void _initializeButtonAnimation() {
    _buttonWidthController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _buttonWidthAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _buttonWidthController, curve: Curves.easeInOutCubic),
    );
  }

  void _setupAudioPlayerListeners() {
    // Listen to audio player state changes
    _player.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingAudio = state.playing;
          
          // Reset state when playback completes
          if (state.processingState == ProcessingState.completed && state.playing == false) {
            _isPlayingAudio = false;
          }
        });
      }
    });
    
    // Listen to position changes to detect playback completion
    _player.positionStream.listen((position) {
      final duration = _player.duration;
      if (duration != null && position >= duration && mounted && _isPlayingAudio) {
        _player.pause();
        _player.seek(Duration.zero);
        
        if (mounted) {
          setState(() => _isPlayingAudio = false);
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
    _buttonWidthController.dispose();
    super.dispose();
  }

  // ============ Audio Recording Methods ============
  
  Future<void> _startAudioRecording() async {
    try {
      _recordingService ??= RecordingService();

      if (mounted && !_isRecording) {
        setState(() => _isRecording = true);
      }

      _currentRecordingPath = await _recordingService!.startAudioRecording();

      if (_currentRecordingPath == null) {
        if (mounted) setState(() => _isRecording = false);
        _showError("Microphone permission is required to record audio");
      }
    } catch (e) {
      if (mounted) setState(() => _isRecording = false);
      _showError("Error starting recording: $e");
    }
  }

  Future<void> _stopAudioRecording() async {
    if (_recordingService == null) return;
    
    try {
      final path = await _recordingService!.stopAudioRecording();
      final finalPath = path ?? _currentRecordingPath;
      
      // Update provider first
      if (finalPath != null && finalPath.isNotEmpty) {
        ref.read(recordedAudioProvider.notifier).state = finalPath;
      }
      
      // Update UI state once
      if (mounted) {
        setState(() {
          _isRecording = false;
          _currentRecordingPath = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRecording = false;
          _currentRecordingPath = null;
        });
      }
      _showError("Error stopping recording: $e");
    }
  }

  Future<void> _deleteAudio() async {
    try {
      final audioPath = ref.read(recordedAudioProvider);
      if (audioPath == null) {
        _showError("No audio to delete");
        return;
      }
      
      // Stop playback if active
      if (_isPlayingAudio) {
        await _player.pause();
        await _player.seek(Duration.zero);
        if (mounted) setState(() => _isPlayingAudio = false);
      }
      
      // Delete the file
      await _recordingService?.deleteFile(audioPath);
      ref.read(recordedAudioProvider.notifier).state = null;
      
      if (mounted) setState(() {});
    } catch (e) {
      _showError("Error deleting audio: $e");
    }
  }

  Future<void> _playAudio() async {
    try {
      final path = ref.read(recordedAudioProvider);
      if (path == null) {
        _showError("No audio recorded");
        return;
      }
      
      final file = File(path);
      if (!file.existsSync()) {
        _showError("Audio file not found");
        return;
      }
      
      if (_isPlayingAudio) {
        await _player.pause();
      } else {
        await _player.setLoopMode(LoopMode.off);
        await _player.setFilePath(path);
        await _player.play();
      }
    } catch (e) {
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
      // First, stop recording
      final path = await _recordingService!.stopVideoRecording(_cameraController!);
      
      // Update UI state BEFORE disposing controller
      if (mounted) {
        setState(() => _isRecordingVideo = false);
      }
      
      // Then dispose controller after state update
      await Future.delayed(const Duration(milliseconds: 100));
      await _cameraController!.dispose();
      _cameraController = null;

      if (path != null && path.isNotEmpty) {
        // Verify file exists before saving
        if (File(path).existsSync()) {
          ref.read(recordedVideoProvider.notifier).state = path;
        } else {
          _showError("Video file not saved properly");
        }
      }
    } catch (e) {
      _showError("Error stopping video recording: $e");
      
      if (mounted) {
        setState(() => _isRecordingVideo = false);
      }
      
      await Future.delayed(const Duration(milliseconds: 100));
      await _cameraController?.dispose();
      _cameraController = null;
    }
  }

  Future<void> _deleteVideo() async {
    try {
      final videoPath = ref.read(recordedVideoProvider);
      if (videoPath == null) {
        _showError("No video to delete");
        return;
      }
      
      // Stop playback if active
      if (_isPlayingVideo) {
        await _videoController?.pause();
        if (mounted) setState(() => _isPlayingVideo = false);
      }
      
      // Dispose and delete
      await _videoController?.dispose();
      _videoController = null;
      await _recordingService?.deleteFile(videoPath);
      ref.read(recordedVideoProvider.notifier).state = null;
      
      if (mounted) setState(() {});
    } catch (e) {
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

      // Initialize video controller with error handling
      try {
        _videoController = VideoPlayerController.file(File(videoPath));
        await _videoController!.initialize();
        
        if (mounted) {
          await _videoController!.play();
          setState(() => _isPlayingVideo = true);
          
          // Listen for completion
          _videoController!.addListener(_videoPlayerListener);
        }
      } catch (initError) {
        _showError("Error initializing video: $initError");
        await _videoController?.dispose();
        _videoController = null;
      }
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
  
  PreferredSizeWidget _buildAppBar() {
    final progress = ref.watch(unifiedProgressProvider);
    return AppBar(
      toolbarHeight: 180,
      backgroundColor: const Color(0xFF1A1A1A),
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: Padding(
        padding: const EdgeInsets.only(top: 50, left: 16, right: 16, bottom: 20),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TopWaveProgress(progress: progress),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, color: Colors.white, size: 24),
            ),
          ],
        ),
      ),
    );
  }
  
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
    final currentQuestion = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: _buildAppBar(),
      body: BackgroundImage(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 60),
                      _buildQuestionHeader(currentQuestion),
                      const SizedBox(height: 28),
                      _buildAnswerTextField(currentAnswer, answers),
                      const SizedBox(height: 24),
                      // Show audio recorder while recording
                      if (_isRecording && _recordingService != null)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          child: AudioRecorderWidget(
                            recorderController: _recordingService!.waveformController,
                            onStop: _stopAudioRecording,
                            onCancel: _stopAudioRecording,
                          ),
                        ),
                      // Show video recorder while recording
                      if (_isRecordingVideo && _cameraController != null)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          child: VideoRecorderWidget(
                            cameraController: _cameraController!,
                            isRecording: _isRecordingVideo,
                            onStop: _stopVideoRecording,
                            width: MediaQuery.of(context).size.width - 40,
                          ),
                        ),
                      // Show media players if they exist
                      if (audio != null && !_isRecording)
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
                      if (video != null && !_isRecordingVideo)
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 12),
                          child: VideoPlayerCard(
                            videoController: _videoController,
                            isPlaying: _isPlayingVideo,
                            onPlayPause: _playVideo,
                            onDelete: _deleteVideo,
                          ),
                        ),
                      if (audio != null || video != null)
                        const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              // Bottom section with audio, video, and next buttons in a row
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
                child: _buildBottomActionRow(hasMedia, audio, video, hasAnswer),
              ),
            ],
          ),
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
      maxLength: 3000,
      maxLines: 9,
      maxChars: 600,
      initialValue: currentAnswer,
      onChanged: (val) => _updateAnswer(val, answers),
    );
  }

  void _updateAnswer(String value, List<String> answers) {
    final updated = List<String>.from(answers);
    
    // Expand list if needed
    while (updated.length <= _currentIndex) {
      updated.add("");
    }
    
    // Update the answer at current index
    updated[_currentIndex] = value;
    ref.read(onboardingAnswersProvider.notifier).state = updated;
  }

  bool _isLastQuestion() => _currentIndex >= _questions.length - 1;
  
  String _getNavigationButtonLabel() => _isLastQuestion() ? "Finish" : "Next";
  
  IconData _getNavigationButtonIcon() => 
      _isLastQuestion() ? Icons.check_rounded : Icons.arrow_forward_rounded;

  Widget _buildBottomActionRow(bool hasMedia, String? audio, String? video, bool hasAnswer) {
    final showRecordButtons = audio == null || video == null;
    
    // Animate button width when record buttons disappear
    if (!showRecordButtons && _buttonWidthController.status != AnimationStatus.completed) {
      _buttonWidthController.forward();
    } else if (showRecordButtons && _buttonWidthController.status == AnimationStatus.completed) {
      _buttonWidthController.reverse();
    }
    
    return Row(
      children: [
        // Audio Record Button - Conditional visibility
        if (audio == null)
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[800],
              border: Border.all(color: Colors.grey[700]!, width: 2),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isRecording ? _stopAudioRecording : _startAudioRecording,
                customBorder: const CircleBorder(),
                child: Icon(
                  _isRecording ? Icons.stop_circle : Icons.mic_none,
                  color: _isRecording ? Colors.red : Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        if (audio == null)
          const SizedBox(width: 12),
        
        // Video Record Button - Conditional visibility
        if (video == null)
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[800],
              border: Border.all(color: Colors.grey[700]!, width: 2),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isRecordingVideo ? _stopVideoRecording : _startVideoRecording,
                customBorder: const CircleBorder(),
                child: Icon(
                  _isRecordingVideo ? Icons.stop_circle : Icons.videocam_outlined,
                  color: _isRecordingVideo ? Colors.red : Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        if (video == null)
          const SizedBox(width: 12),
        
        // Next/Finish Button - Animated expansion
        Expanded(
          child: ScaleTransition(
            scale: Tween<double>(
              begin: showRecordButtons ? 1.0 : 1.0,
              end: showRecordButtons ? 1.0 : 1.0,
            ).animate(_buttonWidthAnimation),
            child: ElevatedButton(
              onPressed: hasAnswer ? _handleNext : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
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
                    _getNavigationButtonLabel(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: hasAnswer ? Colors.white : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _getNavigationButtonIcon(),
                    size: 20,
                    color: hasAnswer ? Colors.white : Colors.grey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
      if (mounted) Navigator.popUntil(context, (route) => route.isFirst);
    });
  }
}
