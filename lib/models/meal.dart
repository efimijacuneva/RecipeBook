import 'json_utils.dart';

/// The short version of a meal that is shown in lists.
class Meal {
  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.category,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: readText(json, 'idMeal') ?? '',
      name: readText(json, 'strMeal') ?? 'Unnamed meal',
      imageUrl: readText(json, 'strMealThumb') ?? '',
      category: readText(json, 'strCategory'),
    );
  }

  final String id;
  final String name;
  final String imageUrl;

  /// Only the search endpoint returns this; it is null for filter results.
  final String? category;

  /// A smaller version of the image, suitable for grids.
  String get thumbnailUrl => imageUrl.isEmpty ? '' : '$imageUrl/medium';
}
