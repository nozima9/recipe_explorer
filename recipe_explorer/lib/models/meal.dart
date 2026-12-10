class Meal {
  final String id;
  final String name;
  final String thumbnail;
  final String category;
  final String area;
  final String instructions;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.category,
    required this.area,
    required this.instructions,
    required this.ingredients,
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
    );
  }

  // Convert Meal object to JSON so it can be saved in favorites (SharedPreferences)
  // Saves ingredients in the same format as the API expects (strIngredient1..20, strMeasure1..20)
  // This ensures compatibility with Meal.fromJson() when loading from storage
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'idMeal': id,
      'strMeal': name,
      'strMealThumb': thumbnail,
      'strCategory': category,
      'strArea': area,
      'strInstructions': instructions,
    };

    // Save ingredients in API-compatible format
    for (int i = 0; i < ingredients.length && i < 20; i++) {
      final ingredient = ingredients[i];
      // Try to parse measure and ingredient name (format: "measure ingredient")
      final parts = ingredient.split(' ');
      if (parts.length >= 2) {
        // Heuristic: first part(s) could be measure, rest is ingredient
        // We'll save the whole string as ingredient and empty measure for simplicity
        // since we can't reliably separate them after combining
        json['strIngredient${i + 1}'] = ingredient;
        json['strMeasure${i + 1}'] = '';
      } else {
        json['strIngredient${i + 1}'] = ingredient;
        json['strMeasure${i + 1}'] = '';
      }
    }
    // Fill remaining slots with empty strings
    for (int i = ingredients.length; i < 20; i++) {
      json['strIngredient${i + 1}'] = '';
      json['strMeasure${i + 1}'] = '';
    }

    return json;
  }
}