
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'experience_providers.dart';

// Step tracking - 0: Experience Selection, 1: Onboarding Selection
final currentOnboardingStepProvider = StateProvider<int>((ref) => 0);

final onboardingAnswersProvider = StateProvider<List<String>>((ref) => []);
final recordedAudioProvider = StateProvider<String?>((ref) => null);
final recordedVideoProvider = StateProvider<String?>((ref) => null);

// Unified progress provider - returns progress as 0.0 to 1.0
// Step 0 (Experience Selection): 0.0 initially, fills as user selects stamps
// Step 1 (Onboarding Selection): 1.0 when on this screen
final unifiedProgressProvider = Provider<double>((ref) {
  final currentStep = ref.watch(currentOnboardingStepProvider);
  final selectedStamps = ref.watch(selectedExperiencesProvider);
  
  if (currentStep == 0) {
    // Experience selection: 0.0 at start, increases when stamps are selected
    return selectedStamps.isNotEmpty ? 0.5 : 0.0;
  } else if (currentStep == 1) {
    // Onboarding selection: 1.0 when on this screen
    return 1.0;
  }
  return 0.0;
});
