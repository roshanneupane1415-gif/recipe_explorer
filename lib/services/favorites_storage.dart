class FavoritesStorage {
  static final Map<String, dynamic> _favorites = {};

  static void add(dynamic meal) {
    final id = meal['idMeal'].toString();
    _favorites[id] = meal;
  }

  static void remove(String id) {
    _favorites.remove(id);
  }

  static bool isFavorite(String id) {
    return _favorites.containsKey(id);
  }

  static List<dynamic> getAll() {
    return _favorites.values.toList();
  }
}