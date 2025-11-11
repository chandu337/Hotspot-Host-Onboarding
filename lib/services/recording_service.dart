import 'dart:io';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class RecordingService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  late final RecorderController _waveformController;
  bool _isWaveformInitialized = false;
  String? _currentRecordingPath; // Track the current recording path

  RecordingService() {
    if (!kIsWeb) {
      _initializeWaveformController();
    }
  }

  void _initializeWaveformController() {
    if (!_isWaveformInitialized && !kIsWeb) {
      _waveformController = RecorderController()
        ..androidEncoder = AndroidEncoder.aac
        ..androidOutputFormat = AndroidOutputFormat.mpeg4
        ..sampleRate = 44100
        ..bitRate = 128000;
      _isWaveformInitialized = true;
    }
  }

  RecorderController get waveformController {
    if (kIsWeb) {
      throw Exception("Waveform controller not available on web");
    }
    if (!_isWaveformInitialized) {
      _initializeWaveformController();
    }
    return _waveformController;
  }

  Future<String?> startAudioRecording() async {
    if (kIsWeb) {
      throw Exception("Audio recording is not supported on web platform");
    }
    
    try {
      // Request microphone permission
      final status = await Permission.microphone.request();
      
      if (status.isDenied) {
        throw Exception("Microphone permission is required to record audio");
      }
      
      if (status.isPermanentlyDenied) {
        throw Exception(
          "Microphone permission was permanently denied. Please enable it in your device settings."
        );
      }
      
      if (status.isGranted) {
        // Ensure waveform controller is initialized
        if (!_isWaveformInitialized) {
          _initializeWaveformController();
        }

        final dir = await getApplicationDocumentsDirectory();
        _currentRecordingPath = "${dir.path}/audio_${DateTime.now().millisecondsSinceEpoch}.m4a";
        
        try {
          // Add a small delay to ensure permissions are fully granted
          await Future.delayed(const Duration(milliseconds: 200));
          
          // Stop any existing recording first
          try {
            await _waveformController.stop();
          } catch (_) {
            // Ignore if nothing is recording
          }
          
          // Start new recording
          await _waveformController.record(path: _currentRecordingPath);
          print("Audio recording started: $_currentRecordingPath");
          return _currentRecordingPath;
        } catch (e) {
          print("Failed to start recording: $e");
          throw Exception("Failed to start recording: $e");
        }
      }
      
      return null;
    } catch (e) {
      print("Error starting recording: $e");
      throw Exception("Error starting recording: $e");
    }
  }

  Future<String?> stopAudioRecording() async {
    try {
      if (!_isWaveformInitialized) {
        throw Exception("Recording service not initialized");
      }
      
      print("🔴 [SERVICE] Stopping waveform controller...");
      final path = await _waveformController.stop();
      print("🔴 [SERVICE] Waveform controller stopped, returned path: $path");
      
      // Use the returned path OR fall back to the stored path
      final finalPath = path ?? _currentRecordingPath;
      print("🔴 [SERVICE] Final path: $finalPath");
      
      // Verify file exists
      if (finalPath != null && finalPath.isNotEmpty) {
        final file = File(finalPath);
        if (await file.exists()) {
          final size = await file.length();
          print("Recorded audio file size: $size bytes");
        }
      }
      
      _currentRecordingPath = null; // Reset for next recording
      return finalPath;
    } catch (e) {
      print("Error stopping recording: $e");
      throw Exception("Error stopping recording: $e");
    }
  }

  Future<void> cancelAudioRecording(String? path) async {
    try {
      if (_isWaveformInitialized) {
        await _waveformController.stop();
      }
      if (path != null) {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e) {
      // Ignore errors during cancellation
    }
  }

  Future<CameraController> initializeCamera() async {
    if (kIsWeb) {
      throw Exception("Camera recording is not supported on web platform");
    }
    
    // Request camera and microphone permissions
    final cameraStatus = await Permission.camera.request();
    final micStatus = await Permission.microphone.request();
    
    if (cameraStatus.isDenied || micStatus.isDenied) {
      throw Exception("Camera and microphone permissions are required to record video");
    }
    
    if (cameraStatus.isPermanentlyDenied || micStatus.isPermanentlyDenied) {
      throw Exception(
        "Camera or microphone permission was permanently denied. Please enable them in your device settings."
      );
    }
    
    if (!cameraStatus.isGranted || !micStatus.isGranted) {
      throw Exception("Camera and microphone permissions are required");
    }

    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      throw Exception("No camera available on this device");
    }

    // Prefer front camera for selfie-style recording
    CameraDescription selectedCamera = cameras.first;
    for (var camera in cameras) {
      if (camera.lensDirection == CameraLensDirection.front) {
        selectedCamera = camera;
        break;
      }
    }

    final controller = CameraController(
      selectedCamera,
      ResolutionPreset.high,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await controller.initialize();
    return controller;
  }

  Future<void> startVideoRecording(CameraController controller) async {
    if (kIsWeb) {
      throw Exception("Video recording is not supported on web platform");
    }
    
    try {
      if (!controller.value.isInitialized) {
        throw Exception("Camera is not initialized");
      }
      
      if (controller.value.isRecordingVideo) {
        throw Exception("Already recording video");
      }
      
      await controller.startVideoRecording();
    } catch (e) {
      throw Exception("Error starting video recording: $e");
    }
  }

  Future<String?> stopVideoRecording(CameraController controller) async {
    if (kIsWeb) {
      return null;
    }
    
    try {
      if (!controller.value.isRecordingVideo) {
        return null;
      }
      
      final file = await controller.stopVideoRecording();
      return file.path;
    } catch (e) {
      throw Exception("Error stopping video recording: $e");
    }
  }

  Future<void> deleteFile(String? path) async {
    if (path != null && path.isNotEmpty) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (e) {
        // Ignore deletion errors
      }
    }
  }

  void dispose() {
    try {
      _audioRecorder.dispose();
    } catch (_) {}
    try {
      if (_isWaveformInitialized) {
        _waveformController.dispose();
      }
    } catch (_) {}
  }
}
