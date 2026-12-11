import 'package:flutter/material.dart';

class FavoritesPage extends StatefulWidget {
  final List<dynamic> favoriteMeals;
  final Function(dynamic) onRemove;
  final Function(dynamic) onOpen;

  const FavoritesPage({
    super.key,
    required this.favoriteMeals,
    required this.onRemove,
    required this.onOpen,
  });

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late List<dynamic> meals;

  @override
  void initState() {
    super.initState();
    meals = List.from(widget.favoriteMeals);
  }
  @override
  void didUpdateWidget(covariant FavoritesPage oldWidget) {
  super.didUpdateWidget(oldWidget);

  meals = List.from(widget.favoriteMeals);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: Colors.orange,
      ),
      body: meals.isEmpty
          ? const Center(
              child: Text('You have no favorite recipes yet.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];

                return Card(
                  child: ListTile(
                    leading: Image.network(
                      meal['strMealThumb'] ?? '',
                      width: 65,
                      height: 65,
                      fit: BoxFit.cover,
                    ),
                    title: Text(meal['strMeal'] ?? ''),
                    subtitle: const Text('Tap to view recipe'),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          meals.removeAt(index);
                        });
                        widget.onRemove(meal);
                      },
                    ),
                    onTap: () {
                      widget.onOpen(meal);
                    },
                  ),
                );
              },
            ),
    );
  }
}