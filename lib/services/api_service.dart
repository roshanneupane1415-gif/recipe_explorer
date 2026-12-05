import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'https://www.themealdb.com/api/json/v1/1';

  Future<List<dynamic>> getRecipes() async {
    final url = Uri.parse('$baseUrl/search.php?s=chicken');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['meals'] ?? [];
    } else {
      throw Exception('Failed to load recipes');
    }
  }
}