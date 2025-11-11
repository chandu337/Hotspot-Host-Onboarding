import 'package:dio/dio.dart';
import '../models/experience_models.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<List<Experience>> fetchExperiences() async {
    try {
      final response = await _dio.get(
        "https://staging.chamberofsecrets.8club.co/v1/experiences?active=true",
      );
      
      print("API Response: ${response.data}");
      
      final data = response.data["data"]["experiences"] as List;
      final experiences = data.map((e) => Experience.fromJson(e)).toList();
      
      // Log each experience to debug image URLs
      for (var exp in experiences) {
        print("Experience: ${exp.name}, Image: ${exp.imageUrl}, Icon: ${exp.iconUrl}");
      }
      
      return experiences;
    } catch (e) {
      print("Error fetching experiences: $e");
      
      // Return mock data for testing
      return [
        Experience(
          id: 1,
          name: "PARTY",
          tagline: "Great vibes",
          description: "Host amazing parties",
          imageUrl: "https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=400",
          iconUrl: "https://api.iconify.design/mdi/party-popper.svg",
        ),
        Experience(
          id: 2,
          name: "DINNER",
          tagline: "Food lovers",
          description: "Host dinner events",
          imageUrl: "https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400",
          iconUrl: "https://api.iconify.design/mdi/food.svg",
        ),
        Experience(
          id: 3,
          name: "BRUNCH",
          tagline: "Morning fun",
          description: "Host brunch gatherings",
          imageUrl: "https://images.unsplash.com/photo-1484723091739-30a097e8f929?w=400",
          iconUrl: "https://api.iconify.design/mdi/coffee.svg",
        ),
      ];
    }
  }
}
