import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/experience_models.dart';
import '../services/api_services.dart';

final apiServiceProvider = Provider((ref) => ApiService());

final experiencesProvider = FutureProvider<List<Experience>>((ref) async {
  return ref.read(apiServiceProvider).fetchExperiences();
});

final selectedExperiencesProvider = StateProvider<List<int>>((ref) => []);
final experienceNoteProvider = StateProvider<String>((ref) => "");
