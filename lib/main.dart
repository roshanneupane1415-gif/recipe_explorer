
import 'package:flutter/material.dart';
import 'services/api_service.dart';

void main() {
  runApp(const RecipeExplorerApp());
}

class RecipeExplorerApp extends StatelessWidget {
  const RecipeExplorerApp({super.key});

  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Recipe Explorer',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.orange,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.orange,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          themeMode: currentTheme,
          home: const HomeScreen(),
        );
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  late Future<List<dynamic>> recipes;
  late Future<dynamic> recipeOfDay;

  String currentSearch = 'Chicken';

  final Map<String, dynamic> favoriteMeals = {};
  final List<dynamic> recentlyViewed = [];

  bool isLoadingRandom = false;

  @override
  void initState() {
    super.initState();
    recipes = ApiService().getRecipes();
    recipeOfDay = ApiService().getRandomRecipe();
  }

  // Search recipes
  void searchRecipes(String query) {
    final search = query.trim();

    if (search.isEmpty) return;

    setState(() {
      currentSearch = search;
      recipes = ApiService().getRecipes(search: search);
    });
  }

  // Load recipes by category
  void loadCategory(String category) {
    setState(() {
      currentSearch = category;
      searchController.clear();
      recipes = ApiService().getRecipesByCategory(category);
    });
  }

  // Load recipes by cuisine area
  void loadArea(String area) {
    setState(() {
      currentSearch = '$area Cuisine';
      searchController.clear();
      recipes = ApiService().getRecipesByArea(area);
    });
  }

  // Add recipe to recently viewed list
  void addToRecentlyViewed(dynamic meal) {
    final id = meal['idMeal'].toString();

    setState(() {
      recentlyViewed.removeWhere(
        (item) => item['idMeal'].toString() == id,
      );

      recentlyViewed.insert(0, meal);

      if (recentlyViewed.length > 10) {
        recentlyViewed.removeLast();
      }
    });
  }

  // Open a recipe and save it to recently viewed
  void openRecipe(dynamic meal) {
    addToRecentlyViewed(meal);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return RecipeDetailsPage(meal: meal);
        },
      ),
    );
  }

  // Open recently viewed page
  void openRecentlyViewed() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return RecentlyViewedPage(
            meals: List.from(recentlyViewed),
            onOpen: openRecipe,
          );
        },
      ),
    );
  }

  // Load a random recipe
  Future<void> openRandomRecipe() async {
    setState(() {
      isLoadingRandom = true;
    });

    try {
      final meal = await ApiService().getRandomRecipe();

      if (!mounted) return;

      setState(() {
        isLoadingRandom = false;
      });

      openRecipe(meal);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoadingRandom = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load a random recipe. Try again.'),
        ),
      );
    }
  }

  // Add or remove favorites
  void toggleFavorite(dynamic meal) {
    final id = meal['idMeal'].toString();

    setState(() {
      if (favoriteMeals.containsKey(id)) {
        favoriteMeals.remove(id);
      } else {
        favoriteMeals[id] = meal;
      }
    });
  }

  // Open favorites page
  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return FavoritesPage(
            favoriteMeals: favoriteMeals.values.toList(),
            onRemove: (meal) {
              setState(() {
                favoriteMeals.remove(meal['idMeal'].toString());
              });
            },
            onOpen: openRecipe,
          );
        },
      ),
    );
  }

  // Change app theme
  void toggleTheme() {
    RecipeExplorerApp.themeNotifier.value =
        RecipeExplorerApp.themeNotifier.value == ThemeMode.light
            ? ThemeMode.dark
            : ThemeMode.light;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Explorer'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Recently Viewed',
            onPressed: openRecentlyViewed,
          ),
          IconButton(
            icon: Icon(
              RecipeExplorerApp.themeNotifier.value == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            tooltip: 'Toggle Dark Mode',
            onPressed: toggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: openFavorites,
          ),
        ],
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

            // Search bar
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {
                    searchRecipes(searchController.text);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: searchRecipes,
            ),

            const SizedBox(height: 15),

            // Random recipe button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoadingRandom ? null : openRandomRecipe,
                icon: isLoadingRandom
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.casino),
                label: Text(
                  isLoadingRandom
                      ? 'Finding a recipe...'
                      : 'Surprise Me! Random Recipe',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Recipe of the Day
            const Text(
              'Recipe of the Day',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            FutureBuilder<dynamic>(
              future: recipeOfDay,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  );
                }

                if (snapshot.hasError || !snapshot.hasData) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Could not load the featured recipe.',
                      ),
                    ),
                  );
                }

                final meal = snapshot.data;

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      openRecipe(meal);
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Image.network(
                          meal['strMealThumb'] ?? '',
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const SizedBox(
                              height: 180,
                              child: Center(
                                child: Icon(
                                  Icons.restaurant,
                                  size: 50,
                                ),
                              ),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal['strMeal'] ?? 'Featured Recipe',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Tap to view ingredients and instructions',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            // Popular categories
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
                return ActionChip(
                  label: Text(category),
                  backgroundColor: Colors.orange.shade100,
                  onPressed: () {
                    loadCategory(category);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 25),

            // Cuisine area filters
            const Text(
              'Explore by Cuisine',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                'British',
                'Chinese',
                'French',
                'Italian',
                'Japanese',
                'Mexican',
                'Thai',
              ].map((area) {
                return ActionChip(
                  label: Text(area),
                  backgroundColor: Colors.orange.shade100,
                  onPressed: () {
                    loadArea(area);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 25),

            // Recipe list heading
            Text(
              'Recipes: $currentSearch',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // Display recipes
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

                if (meals.isEmpty) {
                  return const Text(
                    'No recipes found. Try another search.',
                  );
                }

                return Column(
                  children: meals.map((meal) {
                    final id = meal['idMeal'].toString();
                    final isFavorite = favoriteMeals.containsKey(id);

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
                        trailing: IconButton(
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            toggleFavorite(meal);
                          },
                        ),
                        onTap: () {
                          openRecipe(meal);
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

// Recently Viewed Recipes page
class RecentlyViewedPage extends StatelessWidget {
  final List<dynamic> meals;
  final Function(dynamic) onOpen;

  const RecentlyViewedPage({
    super.key,
    required this.meals,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Viewed Recipes'),
        backgroundColor: Colors.orange,
      ),
      body: meals.isEmpty
          ? const Center(
              child: Text('You have not viewed any recipes yet.'),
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
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.restaurant);
                      },
                    ),
                    title: Text(meal['strMeal'] ?? ''),
                    subtitle: const Text('Recently viewed'),
                    onTap: () {
                      onOpen(meal);
                    },
                  ),
                );
              },
            ),
    );
  }
}

// Favorites page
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

// Recipe details page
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
