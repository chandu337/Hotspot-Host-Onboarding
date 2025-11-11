import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotspot_host_onboarding/screens/onboarding_selection_screen.dart';
import 'package:hotspot_host_onboarding/widgets/custom_textfields.dart';
import 'package:hotspot_host_onboarding/widgets/top_wave_progress.dart';
import 'package:hotspot_host_onboarding/widgets/stamp_card.dart';
import 'package:hotspot_host_onboarding/widgets/background_image.dart';
import '../core/theme/app_theme.dart';
import '../models/experience_models.dart';
import '../providers/experience_providers.dart';
import '../providers/onboarding_providers.dart';

class ExperienceSelectionScreen extends ConsumerStatefulWidget {
  const ExperienceSelectionScreen({super.key});

  @override
  ConsumerState<ExperienceSelectionScreen> createState() =>
      _ExperienceSelectionScreenState();
}

class _ExperienceSelectionScreenState
    extends ConsumerState<ExperienceSelectionScreen> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final experiencesAsync = ref.watch(experiencesProvider);
    final selected = ref.watch(selectedExperiencesProvider);
    final note = ref.watch(experienceNoteProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: BackgroundImage(
        child: SafeArea(
          top: false,
          child: experiencesAsync.when(
            data: (experiences) => _buildContent(experiences, selected, note),
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryBlue),
            ),
            error: (e, _) => _buildErrorWidget(e),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(List<Experience> experiences, List<int> selected, String note) {
    final progress = ref.watch(unifiedProgressProvider);
    
    return Column(
      children: [
        _buildProgressIndicator(progress),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 60),
                _buildHeader(experiences.length),
                const SizedBox(height: 20),
                _buildExperienceCarousel(experiences, selected),
                const SizedBox(height: 32),
                _buildTextField(),
              ],
            ),
          ),
        ),
        _buildNextButton(selected, note),
      ],
    );
  }

  Widget _buildProgressIndicator(double progress) {
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: Container(
        height: 160,
        color: const Color(0xFF1A1A1A),
        padding: const EdgeInsets.only(top: 28, bottom: 20, left: 16, right: 16),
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

  Widget _buildHeader(int experienceCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        const SizedBox(height: 8),
        Text(
          "$experienceCount experiences available",
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildExperienceCarousel(List<Experience> experiences, List<int> selected) {
    // Separate selected and unselected experiences, keeping animations smooth
    final selectedExperiences = experiences.where((e) => selected.contains(e.id)).toList();
    final unselectedExperiences = experiences.where((e) => !selected.contains(e.id)).toList();
    
    // Combine: selected cards first (left), then unselected cards (right)
    final orderedExperiences = [...selectedExperiences, ...unselectedExperiences];
    
    return SizedBox(
      height: 220,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: orderedExperiences.length,
        itemBuilder: (context, index) {
          final exp = orderedExperiences[index];
          final isSelected = selected.contains(exp.id);
          
          return AnimatedSlide(
            offset: isSelected ? Offset.zero : const Offset(0.0, 0.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
            child: StampCard(
              imageUrl: exp.imageUrl,
              iconUrl: exp.iconUrl,
              title: exp.name,
              subtitle: exp.tagline,
              isSelected: isSelected,
              onTap: () {
                _toggleExperience(exp.id, isSelected);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField() {
    return CustomTextField(
      hint: "Describe your perfect hotspot",
      maxLength: 3000,
      maxLines: 8,
      maxChars: 600,
      onChanged: (val) =>
          ref.read(experienceNoteProvider.notifier).state = val,
    );
  }

  Widget _buildNextButton(List<int> selected, String note) {
    final isEnabled = selected.isNotEmpty && note.trim().isNotEmpty;
    
    return Container(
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
          onPressed: isEnabled ? _navigateToOnboarding : null,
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
                color: isEnabled ? Colors.white : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(Object error) {
    return Center(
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
            error.toString(),
            style: const TextStyle(color: Colors.red, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _toggleExperience(int experienceId, bool isSelected) {
    if (isSelected) {
      ref
          .read(selectedExperiencesProvider.notifier)
          .update((s) => s.where((id) => id != experienceId).toList());
    } else {
      ref
          .read(selectedExperiencesProvider.notifier)
          .update((s) => [...s, experienceId]);
    }
  }

  void _navigateToOnboarding() {
    ref.read(currentOnboardingStepProvider.notifier).state = 1;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OnboardingQuestionScreen(),
      ),
    );
  }
}
