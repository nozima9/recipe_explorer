import 'package:flutter/material.dart';
import '../../services/meal_api.dart';
import '../../models/category.dart';
import 'meal_list_screen.dart';
import 'about_screen.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // State variables to track loading, errors, and data
  bool _isLoading = true;
  String? _errorMessage;
  List<Category> _categories = [];

  // API service instance
  final MealApi _mealApi = MealApi();

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  // Load categories from the API
  Future<void> _loadCategories() async {
    // Reset state before loading
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await _mealApi.fetchCategories();
      if (!mounted) return; // Check if widget is still in tree
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return; // Check if widget is still in tree
      // Catch any error from the API and show it to the user
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Explorer'),
        actions: [
          // Search icon to open Search screen
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
            tooltip: 'Search meals',
          ),
          // Favorites icon to open Favorites screen
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoritesScreen()),
              );
            },
            tooltip: 'Favorites',
          ),
          // Info icon to open About screen
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
            tooltip: 'About',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  // Build different UI based on loading/error/success state
  Widget _buildBody() {
    // Show loading spinner while fetching
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Show error message with retry button
    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadCategories,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Show grid of categories
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columns
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85, // Adjust height/width ratio
      ),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        return _buildCategoryCard(category);
      },
    );
  }

  // Build a single category card with image and name
  Widget _buildCategoryCard(Category category) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          // Navigate to meal list screen with selected category name and ID
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MealListScreen(
                categoryName: category.name,
                categoryId: category.id,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Category image
            Expanded(
              child: Image.network(
                category.imageUrl,
                fit: BoxFit.cover,
                // Handle broken images gracefully
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.restaurant, size: 48),
                  );
                },
              ),
            ),
            // Category name
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}