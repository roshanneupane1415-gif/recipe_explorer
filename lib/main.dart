
import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(const RecipeExplorerApp());
}

class RecipeExplorerApp extends StatelessWidget {
  const RecipeExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe Explorer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> recipes;

  @override
  void initState() {
    super.initState();
    recipes = ApiService().getRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Explorer'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discover Delicious Recipes!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Popular Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              children: [
                'Chicken',
                'Beef',
                'Seafood',
                'Dessert',
              ].map((category) {
                return Chip(
                  label: Text(category),
                  backgroundColor: Colors.orange.shade100,
                );
              }).toList(),
            ),

            const SizedBox(height: 25),

            const Text(
              'Featured Recipes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            FutureBuilder<List<dynamic>>(
              future: recipes,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (snapshot.hasError) {
                  return const Text('Could not load recipes.');
                }

                final meals = snapshot.data ?? [];

                return Column(
                  children: meals.map((meal) {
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
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) {
                                return RecipeDetailsPage(
                                  meal: meal,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeDetailsPage extends StatelessWidget {
  final dynamic meal;

  const RecipeDetailsPage({
    super.key,
    required this.meal,
  });

  @override
  Widget build(BuildContext context) {
    final ingredients = List.generate(20, (index) {
      final ingredient = meal['strIngredient${index + 1}'] ?? '';
      final measure = meal['strMeasure${index + 1}'] ?? '';

      if (ingredient.trim().isEmpty) {
        return null;
      }

      return '$ingredient - $measure';
    }).whereType<String>().toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              meal['strMealThumb'] ?? '',
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
            ),

            const SizedBox(height: 20),

            Text(
              meal['strMeal'] ?? 'Recipe',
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
              meal['strInstructions'] ??
                  'No instructions available.',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
