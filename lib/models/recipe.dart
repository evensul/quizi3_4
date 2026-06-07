class Recipe {
  int id;
  String name;
  String image;
  String difficulty;
  String cuisine;
  int prepTimeMinutes;
  int cookTimeMinutes;
  int servings;
  int caloriesPerServing;
  double rating;
  List<String> ingredients;
  List<String> instructions;

  Recipe({
    required this.id,
    required this.name,
    required this.image,
    required this.difficulty,
    required this.cuisine,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.caloriesPerServing,
    required this.rating,
    required this.ingredients,
    required this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      name: json['name'],
      image: json['image'] ?? '',
      difficulty: json['difficulty'] ?? 'Unknown',
      cuisine: json['cuisine'] ?? 'Unknown',
      prepTimeMinutes: json['prepTimeMinutes'] ?? 0,
      cookTimeMinutes: json['cookTimeMinutes'] ?? 0,
      servings: json['servings'] ?? 1,
      caloriesPerServing: json['caloriesPerServing'] ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      ingredients: List<String>.from(json['ingredients'] ?? []),
      instructions: List<String>.from(json['instructions'] ?? []),
    );
  }
}