
import 'package:flutter_riverpod/legacy.dart';

final onboardingAnswersProvider = StateProvider<List<String>>((ref) => []);
final recordedAudioProvider = StateProvider<String?>((ref) => null);
final recordedVideoProvider = StateProvider<String?>((ref) => null);
