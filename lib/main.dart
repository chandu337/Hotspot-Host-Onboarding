import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hotspot_host_onboarding/screens/experience_selection_screen.dart';
import 'package:hotspot_host_onboarding/core/theme/app_theme.dart';


void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Hotspot Host Onboarding",
      theme: AppTheme.theme,
      home: const ExperienceSelectionScreen(),
    );
  }
}
