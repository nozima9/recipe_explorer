import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class MealApi {
  // Base URL for TheMealDB API
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const Duration timeout = Duration(seconds: 1);
  // Fetch all meal categories from the API
  Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse('$_baseUrl/categories.php')).timeout(timeout, onTimeout: () {
      throw Exception('Request timed out. Please try again later.');
    });
  
    // Check if request was successful
    if (response.statusCode != 200) {
      throw Exception('Failed to load categories: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    final List<dynamic> categoriesJson = data['categories'];

    // Convert each JSON object to a Category object
    return categoriesJson.map((json) => Category.fromJson(json)).toList();
  }

  // Fetch meals filtered by category name
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/filter.php?c=$category'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load meals: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    // IMPORTANT: API returns {"meals": null} when no meals found
    // Must check for null before using the list
    if (data['meals'] == null) {
      return [];
    }

    final List<dynamic> mealsJson = data['meals'];
    return mealsJson.map((json) => Meal.fromJson(json)).toList();
  }

  // Fetch full meal details by ID
  // Returns null if meal not found (API returns meals: null)
  Future<Meal?> fetchMealDetail(String id) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/lookup.php?i=$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load meal detail: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    // Check if meal was found
    if (data['meals'] == null) {
      return null;
    }

    final List<dynamic> mealsJson = data['meals'];
    if (mealsJson.isEmpty) {
      return null;
    }

    return Meal.fromJson(mealsJson.first);
  }

  // Search meals by name/query string
  Future<List<Meal>> searchMeals(String query) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/search.php?s=$query'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to search meals: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);

    // API returns {"meals": null} when no results found
    if (data['meals'] == null) {
      return [];
    }

    final List<dynamic> mealsJson = data['meals'];
    return mealsJson.map((json) => Meal.fromJson(json)).toList();
  }
}