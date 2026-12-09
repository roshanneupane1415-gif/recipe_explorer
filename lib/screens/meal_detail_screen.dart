import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RecipeDetailsPage extends StatelessWidget {
  final dynamic meal;

  const RecipeDetailsPage({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    final String mealId = meal['idMeal'].toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.orange,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: ApiService().getRecipeDetails(mealId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text('Could not load recipe details.'),
            );
          }

          final fullMeal = snapshot.data!;

          final ingredients = List.generate(20, (index) {
            final ingredient =
                fullMeal['strIngredient${index + 1}'] ?? '';
            final measure =
                fullMeal['strMeasure${index + 1}'] ?? '';

            if (ingredient.trim().isEmpty) {
              return null;
            }

            return '$ingredient - $measure';
          }).whereType<String>().toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  fullMeal['strMealThumb'] ?? '',
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 20),
                Text(
                  fullMeal['strMeal'] ?? 'Recipe',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Ingredients',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...ingredients.map((item) {
                  return ListTile(
                    leading: const Icon(
                      Icons.check_circle,
                      color: Colors.orange,
                    ),
                    title: Text(item),
                  );
                }),
                const SizedBox(height: 20),
                const Text(
                  'Cooking Instructions',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  fullMeal['strInstructions'] ??
                      'No instructions available.',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}