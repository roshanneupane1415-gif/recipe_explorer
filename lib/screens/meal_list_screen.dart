import 'package:flutter/material.dart';
import '../widgets/meal_card.dart';

class MealListScreen extends StatelessWidget {
  final List<dynamic> meals;
  final Function(dynamic) onOpen;

  const MealListScreen({
    super.key,
    required this.meals,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    if (meals.isEmpty) {
      return const Center(
        child: Text('No recipes found. Try another search.'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: meals.length,
      itemBuilder: (context, index) {
        final meal = meals[index];

        return MealCard(
          meal: meal,
          onTap: () => onOpen(meal),
        );
      },
    );
  }
}