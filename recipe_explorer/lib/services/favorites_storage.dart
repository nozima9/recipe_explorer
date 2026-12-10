import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

class FavoritesStorage {
  static const String _favoritesKey = 'favorite_meals';

  Future<SharedPreferences> _getPrefs() async {
    return await SharedPreferences.getInstance();
  }

  Future<List<Meal>> getFavorites() async {
    final prefs = await _getPrefs();
    final List<String> favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    return favoritesJson
        .map((jsonString) => Meal.fromJson(jsonDecode(jsonString)))
        .toList();
  }

  Future<bool> isFavorite(String id) async {
    final prefs = await _getPrefs();
    final List<String> favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    for (final jsonString in favoritesJson) {
      final itemJson = jsonDecode(jsonString);
      if (itemJson['idMeal'] == id) {
        return true;
      }
    }
    return false;
  }

  Future<void> addFavorite(Meal meal) async {
    final prefs = await _getPrefs();
    final List<String> favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    for (final jsonString in favoritesJson) {
      final itemJson = jsonDecode(jsonString);
      if (itemJson['idMeal'] == meal.id) {
        return;
      }
    }

    favoritesJson.add(jsonEncode(meal.toJson()));
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  Future<void> removeFavorite(String id) async {
    final prefs = await _getPrefs();
    final List<String> favoritesJson = prefs.getStringList(_favoritesKey) ?? [];

    favoritesJson.removeWhere((jsonString) {
      final itemJson = jsonDecode(jsonString);
      return itemJson['idMeal'] == id;
    });

    await prefs.setStringList(_favoritesKey, favoritesJson);
  }
}