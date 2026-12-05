import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  // Search recipes by name
  Future<List<dynamic>> getRecipes({String search = 'chicken'}) async {
    final url = Uri.parse(
      '$baseUrl/search.php?s=${Uri.encodeComponent(search)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Failed to load recipes');
    }
  }

  // Get recipes by category
  Future<List<dynamic>> getRecipesByCategory(String category) async {
    final url = Uri.parse(
      '$baseUrl/filter.php?c=${Uri.encodeComponent(category)}',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Failed to load category');
    }
  }

  // Get complete recipe details using food ID
  Future<Map<String, dynamic>> getRecipeDetails(String id) async {
    final url = Uri.parse('$baseUrl/lookup.php?i=$id');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['meals'] != null && data['meals'].isNotEmpty) {
        return data['meals'][0];
      }

      throw Exception('Recipe details not found');
    } else {
      throw Exception('Failed to load recipe details');
    }
  }
Future<Map<String, dynamic>> getRandomRecipe() async {
  final url = Uri.parse('$baseUrl/random.php');

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    if (data['meals'] != null && data['meals'].isNotEmpty) {
      return data['meals'][0];
    }

    throw Exception('Random recipe not found');
  } else {
    throw Exception('Failed to load random recipe');
  }
 }
// Get recipes by cuisine area
Future<List<dynamic>> getRecipesByArea(String area) async {
  final url = Uri.parse(
    '$baseUrl/filter.php?a=${Uri.encodeComponent(area)}',
  );

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['meals'] ?? [];
  } else {
    throw Exception('Failed to load recipes by area');
  }
 }
}