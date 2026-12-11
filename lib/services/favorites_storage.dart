
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  static const String _key = 'favorite_meals';

  static Future<void> add(dynamic meal) async {
    final prefs = await SharedPreferences.getInstance();

    final favorites = await getAll();
    final id = meal['idMeal'].toString();

    favorites.removeWhere(
      (item) => item['idMeal'].toString() == id,
    );

    favorites.add(Map<String, dynamic>.from(meal));

    await prefs.setString(_key, jsonEncode(favorites));
  }

  static Future<void> remove(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getAll();

    favorites.removeWhere(
      (meal) => meal['idMeal'].toString() == id,
    );

    await prefs.setString(_key, jsonEncode(favorites));
  }

  static Future<bool> isFavorite(String id) async {
    final favorites = await getAll();

    return favorites.any(
      (meal) => meal['idMeal'].toString() == id,
    );
  }

  static Future<List<dynamic>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_key);

    if (savedData == null) {
      return [];
    }

    final decoded = jsonDecode(savedData);

    return List<dynamic>.from(decoded);
  }
}
