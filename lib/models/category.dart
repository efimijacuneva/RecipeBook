import 'json_utils.dart';

/// A food category, such as "Seafood" or "Dessert".
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: readText(json, 'idCategory') ?? '',
      name: readText(json, 'strCategory') ?? '',
      imageUrl: readText(json, 'strCategoryThumb') ?? '',
      description: _cleanDescription(
        readText(json, 'strCategoryDescription') ?? '',
      ),
    );
  }

  final String id;
  final String name;
  final String imageUrl;
  final String description;

  /// Removes citation marks such as "[1]" and collapses line breaks.
  static String _cleanDescription(String text) {
    return text
        .replaceAll(RegExp(r'\[\d+\]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
