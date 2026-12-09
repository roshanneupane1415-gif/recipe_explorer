import 'package:flutter/material.dart';

class MealCard extends StatelessWidget {
  final dynamic meal;
  final VoidCallback onTap;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Image.network(
          meal['strMealThumb'] ?? '',
          width: 65,
          height: 65,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.restaurant);
          },
        ),
        title: Text(meal['strMeal'] ?? ''),
        subtitle: const Text('Tap to view recipe'),
        onTap: onTap,
      ),
    );
  }
}