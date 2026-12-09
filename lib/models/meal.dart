class Meal {
  final String id;
  final String name;
  final String image;
  final Map<String, dynamic> data;

  Meal({
    required this.id,
    required this.name,
    required this.image,
    required this.data,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      data: json,
    );
  }
}