import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotspot_host_onboarding/screens/onboarding_selection_screen.dart';
import 'package:hotspot_host_onboarding/widgets/custom_textfields.dart';
import 'package:hotspot_host_onboarding/widgets/wave_animation.dart';
import 'package:hotspot_host_onboarding/widgets/stamp_card.dart';
import '../core/theme/app_theme.dart';
import '../providers/experience_providers.dart';

class ExperienceSelectionScreen extends ConsumerStatefulWidget {
  const ExperienceSelectionScreen({super.key});

  @override
  ConsumerState<ExperienceSelectionScreen> createState() =>
      _ExperienceSelectionScreenState();
}

class _ExperienceSelectionScreenState
    extends ConsumerState<ExperienceSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    final experiencesAsync = ref.watch(experiencesProvider);
    final selected = ref.watch(selectedExperiencesProvider);
    final note = ref.watch(experienceNoteProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        top: false,
        child: experiencesAsync.when(
          data: (experiences) {
            return Column(
              children: [
                // Wave animation header - very thin
                WaveAnimation(
                  height: 30,
                  color1: const Color(0xFF6C63FF),
                  color2: const Color(0xFF9B95FF),
                  speed: 1.5,
                  progress: selected.isNotEmpty 
                      ? (selected.length / experiences.length).clamp(0.0, 1.0)
                      : 0.0,
                ),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        // Title - White color as per design
                        const Text(
                          "What kind of experiences do you want to host?",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 28),
                        
                        // Horizontal carousel with stamp cards
                        SizedBox(
                          height: 220,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            itemCount: experiences.length,
                            itemBuilder: (context, index) {
                              final exp = experiences[index];
                              final isSelected = selected.contains(exp.id);
                              return StampCard(
                                imageUrl: exp.imageUrl,
                                iconUrl: exp.iconUrl,
                                title: exp.name,
                                subtitle: exp.tagline,
                                isSelected: isSelected,
                                onTap: () {
                                  if (isSelected) {
                                    ref
                                        .read(selectedExperiencesProvider.notifier)
                                        .update((s) => s.where((id) => id != exp.id).toList());
                                  } else {
                                    ref
                                        .read(selectedExperiencesProvider.notifier)
                                        .update((s) => [...s, exp.id]);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Text field with proper styling
                        CustomTextField(
                          hint: "Describe your perfect hotspot",
                          maxLength: 250,
                          maxLines: 5,
                          onChanged: (val) =>
                              ref.read(experienceNoteProvider.notifier).state = val,
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Next button - STICKY at bottom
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
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: selected.isNotEmpty && note.trim().isNotEmpty
                          ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const OnboardingQuestionScreen(),
                                ),
                              )
                          : null,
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
                          const Text(
                            "Next",
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 20,
                            color: selected.isNotEmpty && note.trim().isNotEmpty
                                ? Colors.white
                                : Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.primaryBlue),
          ),
          error: (e, _) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  "Error loading experiences",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
