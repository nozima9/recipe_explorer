class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;
  final String youtube;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
    this.youtube = '',
  });

  // Create a Meal object from JSON data returned by the API
  // Handles NULL values with ?? '' so the app never crashes
  factory Meal.fromJson(Map<String, dynamic> json) {
    // Build ingredients list by looping 1 to 20
    // The API has separate fields: strIngredient1..20 and strMeasure1..20
    final List<String> ingredientsList = [];
    for (int i = 1; i <= 20; i++) {
      final String ingredient = json['strIngredient$i']?.trim() ?? '';
      final String measure = json['strMeasure$i']?.trim() ?? '';
      // Only add if ingredient name is not empty
      if (ingredient.isNotEmpty) {
        ingredientsList.add('$measure $ingredient'.trim());
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      thumbnail: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      ingredients: ingredientsList,
      youtube: (json['strYoutube'] ?? '').trim(),
    );
  }

  // Convert Meal object to JSON for SharedPreferences storage
  // Simple format: save ingredients as a list directly
  // This matches what Meal.fromJson expects when loading from storage
  Map<String, dynamic> toJson() {
    return {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
      'ingredients': ingredients,
      'strYoutube': youtube,
    };
  }
}