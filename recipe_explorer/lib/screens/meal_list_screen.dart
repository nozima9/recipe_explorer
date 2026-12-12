import 'package:flutter/material.dart';
import '../../services/meal_api.dart';
import '../../models/meal.dart';
import '../../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String categoryName;
  final String? categoryId; // Optional: for future use with category ID

  const MealListScreen({
    super.key,
    required this.categoryName,
    this.categoryId,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  // State variables to track loading, errors, and data
  bool _isLoading = true;
  String? _errorMessage;
  List<Meal> _meals = [];

  // API service instance
  final MealApi _mealApi = MealApi();

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  // Load meals for this category from the API
  Future<void> _loadMeals() async {
    // Reset state before loading
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meals = await _mealApi.fetchMealsByCategory(widget.categoryName);
      if (!mounted) return; // Check if widget is still in tree
      setState(() {
        _meals = meals;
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
      appBar: AppBar(title: Text(widget.categoryName)),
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
                onPressed: _loadMeals,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Show empty state if no meals found
    if (_meals.isEmpty) {
      return const Center(
        child: Text('No meals found in this category'),
      );
    }

    // Show list of meals with pull-to-refresh
    // RefreshIndicator wraps the scrollable content
    // onRefresh calls _loadMeals and returns its Future
    // physics: AlwaysScrollableScrollPhysics() ensures refresh works even with few items
    return RefreshIndicator(
      onRefresh: _loadMeals,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: _meals.length,
        itemBuilder: (context, index) {
          final meal = _meals[index];
          return MealCard(
            meal: meal,
            onTap: () {
              // Navigate to meal detail screen with selected meal ID
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MealDetailScreen(mealId: meal.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}