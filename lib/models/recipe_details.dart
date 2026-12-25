import 'json_utils.dart';

/// One ingredient together with its optional measurement.
class Ingredient {
  const Ingredient({required this.name, this.measure});

  final String name;
  final String? measure;
}

/// The complete recipe shown on the details screen.
class RecipeDetails {
  const RecipeDetails({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.instructions,
    required this.ingredients,
    this.category,
    this.area,
    this.youtubeUrl,
  });

  factory RecipeDetails.fromJson(Map<String, dynamic> json) {
    return RecipeDetails(
      id: readText(json, 'idMeal') ?? '',
      name: readText(json, 'strMeal') ?? 'Unnamed meal',
      imageUrl: readText(json, 'strMealThumb') ?? '',
      category: readText(json, 'strCategory'),
      // Some meals have no area, only a country.
      area: readText(json, 'strArea') ?? readText(json, 'strCountry'),
      instructions: _parseInstructions(readText(json, 'strInstructions') ?? ''),
      ingredients: _parseIngredients(json),
      youtubeUrl: _parseYoutubeUrl(readText(json, 'strYoutube')),
    );
  }

  /// TheMealDB numbers its ingredient fields from 1 to 20.
  static const int _maxIngredients = 20;

  final String id;
  final String name;
  final String imageUrl;
  final String? category;
  final String? area;

  /// The instructions, one entry per paragraph.
  final List<String> instructions;
  final List<Ingredient> ingredients;

  /// Null when the recipe has no video or the link is not a valid web address.
  final Uri? youtubeUrl;

  static List<Ingredient> _parseIngredients(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= _maxIngredients; i++) {
      final name = readText(json, 'strIngredient$i');
      if (name != null) {
        ingredients.add(
          Ingredient(name: name, measure: readText(json, 'strMeasure$i')),
        );
      }
    }
    return ingredients;
  }

  static List<String> _parseInstructions(String text) {
    return text
        .split(RegExp(r'[\r\n]+'))
        .map((paragraph) => paragraph.trim())
        .where((paragraph) => paragraph.isNotEmpty)
        .toList();
  }

  static Uri? _parseYoutubeUrl(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return null;
    return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
  }
}
