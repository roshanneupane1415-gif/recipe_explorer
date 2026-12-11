import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'meal_detail_screen.dart';
import 'favorites_screen.dart';
import '../services/api_service.dart';
import '../services/favorites_storage.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {

  int selectedIndex = 0;

  final TextEditingController searchController =
      TextEditingController();

  Future<List<dynamic>>? searchResults;

  List<dynamic> favoriteMeals = [];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final meals = await FavoritesStorage.getAll();

    if (!mounted) return;

    setState(() {
      favoriteMeals = meals;
    });
  }

  void searchRecipes(String query) {
    if (query.trim().isEmpty) return;

    setState(() {
      searchResults =
          ApiService().getRecipes(search: query.trim());
    });
  }

  void openRecipe(dynamic meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            RecipeDetailsPage(meal: meal),
      ),
    );
  }

  Future<void> removeFavorite(dynamic meal) async {
    final id = meal['idMeal'].toString();

    await FavoritesStorage.remove(id);
    await loadFavorites();
  }

  Widget buildSearchPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Recipes'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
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

            const SizedBox(height: 20),

            Expanded(
              child: searchResults == null
                  ? const Center(
                      child: Text('Search for your favorite recipes.'),
                    )
                  : FutureBuilder<List<dynamic>>(
                      future: searchResults,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return const Center(
                            child: Text('Could not load recipes.'),
                          );
                        }

                        final meals = snapshot.data ?? [];

                        if (meals.isEmpty) {
                          return const Center(
                            child: Text('No recipes found.'),
                          );
                        }

                        return ListView.builder(
                          itemCount: meals.length,
                          itemBuilder: (context, index) {
                            final meal = meals[index];

                            return Card(
                              child: ListTile(
                                leading: Image.network(
                                  meal['strMealThumb'] ?? '',
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                                title: Text(
                                  meal['strMeal'] ?? '',
                                ),
                                subtitle: const Text(
                                  'Tap to view recipe',
                                ),
                                onTap: () => openRecipe(meal),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: [
          const HomeScreen(),

          buildSearchPage(),

          FavoritesPage(
            favoriteMeals: favoriteMeals,
            onRemove: removeFavorite,
            onOpen: openRecipe,
          ),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.orange,

        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 2) {
            loadFavorites();
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}