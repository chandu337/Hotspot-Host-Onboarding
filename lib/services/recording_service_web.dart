// Web implementation that throws errors when recording is attempted
class RecordingService {
  // Dummy controller for web
  dynamic get waveformController => null;

  Future<String?> startAudioRecording() async {
    throw Exception("Audio recording is not supported on web platform");
  }

  Future<String?> stopAudioRecording() async {
    return null;
  }

  Future<void> cancelAudioRecording(String? path) async {
    // No-op on web
  }

  Future<dynamic> initializeCamera() async {
    throw Exception("Camera recording is not supported on web platform");
  }

  Future<void> startVideoRecording(dynamic controller) async {
    throw Exception("Video recording is not supported on web platform");
  }

  Future<String?> stopVideoRecording(dynamic controller) async {
    return null;
  }

  Future<void> deleteFile(String? path) async {
    // No-op on web
  }

  void dispose() {
    // No-op on web
  }
}
