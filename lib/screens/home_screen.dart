import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/favorites_storage.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController =
      TextEditingController();

  late Future<List<dynamic>> recipes;
  late Future<dynamic> recipeOfDay;

  String currentSearch = 'Chicken';

  Map<String, dynamic> favoriteMeals = {};
  final List<dynamic> recentlyViewed = [];

  bool isLoadingRandom = false;

  @override
void initState() {
  super.initState();
  recipes = ApiService().getRecipes();
  recipeOfDay = ApiService().getRandomRecipe();
  loadFavorites();
}

Future<void> loadFavorites() async {
  final savedFavorites = await FavoritesStorage.getAll();

  if (!mounted) return;

  setState(() {
    favoriteMeals = {
      for (final meal in savedFavorites)
        meal['idMeal'].toString(): meal,
    };
  });
}

  void searchRecipes(String query) {
    final search = query.trim();
    if (search.isEmpty) return;

    setState(() {
      currentSearch = search;
      recipes = ApiService().getRecipes(search: search);
    });
  }

  void loadCategory(String category) {
    setState(() {
      currentSearch = category;
      searchController.clear();
      recipes = ApiService().getRecipesByCategory(category);
    });
  }

  void loadArea(String area) {
    setState(() {
      currentSearch = '$area Cuisine';
      searchController.clear();
      recipes = ApiService().getRecipesByArea(area);
    });
  }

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

  void openRecipe(dynamic meal) {
    addToRecentlyViewed(meal);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailsPage(meal: meal),
      ),
    );
  }

  void openRecentlyViewed() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecentlyViewedPage(
          meals: List.from(recentlyViewed),
          onOpen: openRecipe,
        ),
      ),
    );
  }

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

   Future<void> toggleFavorite(dynamic meal) async {
  final id = meal['idMeal'].toString();
  final alreadyFavorite = favoriteMeals.containsKey(id);

  setState(() {
    if (alreadyFavorite) {
      favoriteMeals.remove(id);
    } else {
      favoriteMeals[id] = meal;
    }
  });

  if (alreadyFavorite) {
    await FavoritesStorage.remove(id);
  } else {
    await FavoritesStorage.add(meal);
  }
}

  void openFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesPage(
          favoriteMeals: favoriteMeals.values.toList(),
          onRemove: (meal) async {
  final id = meal['idMeal'].toString();

  setState(() {
    favoriteMeals.remove(id);
  });

  await FavoritesStorage.remove(id);
},
          onOpen: openRecipe,
        ),
      ),
    );
  }

  void toggleTheme() {
    final notifier = ThemeNotifier.themeNotifier;

    notifier.value = notifier.value == ThemeMode.light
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
            icon: const Icon(Icons.dark_mode),
            tooltip: 'Toggle Dark Mode',
            onPressed: toggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: openFavorites,
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutScreen(),
                ),
              );
            },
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

            TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () =>
                      searchRecipes(searchController.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: searchRecipes,
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    isLoadingRandom ? null : openRandomRecipe,
                icon: const Icon(Icons.casino),
                label: Text(
                  isLoadingRandom
                      ? 'Finding a recipe...'
                      : 'Surprise Me! Random Recipe',
                ),
              ),
            ),

            const SizedBox(height: 25),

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
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.hasError) {
                  return const Text(
                    'Could not load the featured recipe.',
                  );
                }

                final meal = snapshot.data;

                return Card(
                  child: ListTile(
                    leading: Image.network(
                      meal['strMealThumb'] ?? '',
                      width: 65,
                      height: 65,
                      fit: BoxFit.cover,
                    ),
                    title: Text(meal['strMeal'] ?? ''),
                    subtitle: const Text(
                      'Tap to view recipe',
                    ),
                    onTap: () => openRecipe(meal),
                  ),
                );
              },
            ),

            const SizedBox(height: 25),

            const Text(
              'Popular Categories',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Wrap(
              spacing: 10,
              children: ['Chicken', 'Beef', 'Seafood', 'Dessert']
                  .map(
                    (category) => ActionChip(
                      label: Text(category),
                      onPressed: () => loadCategory(category),
                    ),
                  )
                  .toList(),
            ),

            const SizedBox(height: 25),

            const Text(
              'Explore by Cuisine',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Wrap(
              spacing: 10,
              children: [
                'British',
                'Chinese',
                'French',
                'Italian',
                'Japanese',
                'Mexican',
                'Thai',
              ].map(
                (area) => ActionChip(
                  label: Text(area),
                  onPressed: () => loadArea(area),
                ),
              ).toList(),
            ),

            const SizedBox(height: 25),

            Text(
              'Recipes: $currentSearch',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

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
                  return const Text('No recipes found.');
                }

                return Column(
                  children: meals.map((meal) {
                    final id = meal['idMeal'].toString();
                    final isFavorite =
                        favoriteMeals.containsKey(id);

                    return Card(
                      child: ListTile(
                        leading: Image.network(
                          meal['strMealThumb'] ?? '',
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                        ),
                        title: Text(meal['strMeal'] ?? ''),
                        trailing: IconButton(
                          icon: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () => toggleFavorite(meal),
                        ),
                        onTap: () => openRecipe(meal),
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
      ),
      body: meals.isEmpty
          ? const Center(
              child: Text('You have not viewed any recipes yet.'),
            )
          : ListView.builder(
              itemCount: meals.length,
              itemBuilder: (context, index) {
                final meal = meals[index];

                return ListTile(
                  leading: Image.network(
                    meal['strMealThumb'] ?? '',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                  title: Text(meal['strMeal'] ?? ''),
                  onTap: () => onOpen(meal),
                );
              },
            ),
    );
  }
}

class ThemeNotifier {
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);
}