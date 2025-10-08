// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/story_model.dart';

class ApiService {
  // This is the base URL for all your API calls.
  final String _baseUrl = "https://backend-api-623122955409.asia-south2.run.app";

  // Method for your main page
  Future<List<Story>> fetchStories() async {
    // It uses the base URL and adds the correct path.
    final response = await http.get(Uri.parse('$_baseUrl/api/stories?min_sources=2'));
    
    if (response.statusCode == 200) {
      Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      List<dynamic> body = jsonResponse['stories'];
      List<Story> stories = body.map((dynamic item) => Story.fromJson(item)).toList();
      return stories;
    } else {
      throw Exception('Failed to load stories');
    }
  }

  // Method for your detail page
  Future<StoryDetail> fetchStoryDetail(String storyId) async {
    // It also uses the base URL and adds the story ID.
    final response = await http.get(Uri.parse('$_baseUrl/api/story/$storyId'));

    if (response.statusCode == 200) {
      return StoryDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load story details');
    }
  }
}