class Meal {
  final String id;
  final String title;
  final String imageUrl;
  final String category;
  final String area;
  final List<String> ingredients;
  final List<String> instructions;
  final String youtubeLink;

  Meal({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.category = '',
    this.area = '',
    this.ingredients = const [],
    this.instructions = const [],
    this.youtubeLink = '',
  });

  // Alias getters for UI compatibility
  String get name => title;
  String get thumbnail => imageUrl;

  // For category filter API response
  factory Meal.fromJsonFilter(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal']?.toString() ?? '',
      title: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
    );
  }

  // Main fromJson for search/detail
  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> ingredients = [];
    List<String> instructions = [];

    // Extract ingredients
    for (int i = 1; i <= 20; i++) {
      String? ingredient = json['strIngredient$i'];
      String? measure = json['strMeasure$i'];
      if (ingredient != null && ingredient.isNotEmpty && ingredient.trim().isNotEmpty) {
        String formattedIngredient = measure != null && measure.isNotEmpty
            ? '$measure $ingredient'
            : ingredient;
        ingredients.add(formattedIngredient);
      }
    }

    // Get instructions
    String? instructionText = json['strInstructions'];
    if (instructionText != null && instructionText.isNotEmpty) {
      instructions = instructionText
          .split('\r\n')
          .where((s) => s.trim().isNotEmpty)
          .toList();
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      title: json['strMeal'] ?? '',
      imageUrl: json['strMealThumb'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      ingredients: ingredients,
      instructions: instructions,
      youtubeLink: json['strYoutube'] ?? '',
    );
  }

  // For storage
  Map<String, dynamic> toStorageJson() {
    return {
      'id': id,
      'title': title,
      'imageUrl': imageUrl,
      'category': category,
      'area': area,
      'ingredients': ingredients,
      'instructions': instructions,
      'youtubeLink': youtubeLink,
    };
  }

  // For loading from storage
  factory Meal.fromStorageJson(Map<String, dynamic> json) {
    return Meal(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      category: json['category'] ?? '',
      area: json['area'] ?? '',
      ingredients: (json['ingredients'] as List?)?.cast<String>() ?? [],
      instructions: (json['instructions'] as List?)?.cast<String>() ?? [],
      youtubeLink: json['youtubeLink'] ?? '',
    );
  }
}