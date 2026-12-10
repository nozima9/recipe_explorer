import 'package:flutter/material.dart';
import '../../services/meal_api.dart';
import '../../models/meal.dart';
import '../../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final MealApi _mealApi = MealApi();

  bool _isLoading = false;
  String? _errorMessage;
  List<Meal> _results = [];
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
    });

    try {
      final meals = await _mealApi.searchMeals(trimmedQuery);
      if (mounted) {
        setState(() {
          _results = meals;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
          _results = [];
        });
      }
    }
  }

  void _onSearchSubmitted(String query) {
    _performSearch(query);
  }

  void _onRetry() {
    _performSearch(_searchController.text);
  }

  void _onClear() {
    _searchController.clear();
    setState(() {
      _hasSearched = false;
      _results = [];
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Meals'),
        // Clear button is in the TextField suffixIcon, no need for duplicate in AppBar
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Type a meal name to search',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _onClear,
                      )
                    : null,
              ),
              onSubmitted: _onSearchSubmitted,
              textInputAction: TextInputAction.search,
            ),
          ),
          // Results area
          Expanded(
            child: _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    // Show loading indicator while searching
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
                onPressed: _onRetry,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    // Before first search: show hint text
    if (!_hasSearched) {
      return const Center(
        child: Text(
          'Type a meal name to search',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // After search with no results
    if (_results.isEmpty) {
      final query = _searchController.text.trim();
      return Center(
        child: Text(
          query.isEmpty
              ? 'No meals found'
              : 'No meals found for "$query"',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // Show results with MealCard
    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final meal = _results[index];
        return MealCard(
          meal: meal,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MealDetailScreen(mealId: meal.id),
              ),
            );
          },
        );
      },
    );
  }
}