import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/recipe_details.dart';

/// An API failure with a [message] that can be shown to the user.
class MealServiceException implements Exception {
  const MealServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Handles all communication with TheMealDB.
class MealService {
  MealService({http.Client? client}) : _client = client ?? http.Client();

  static const String _host = 'www.themealdb.com';
  static const String _basePath = '/api/json/v1/1';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  /// Returns all food categories.
  Future<List<Category>> fetchCategories() async {
    final items = await _getList('categories.php', 'categories');
    return items
        .map(Category.fromJson)
        .where((category) => category.name.isNotEmpty)
        .toList();
  }

  /// Returns all meals that belong to [category].
  Future<List<Meal>> fetchMealsByCategory(String category) async {
    return _parseMeals(await _getList('filter.php', 'meals', {'c': category}));
  }

  /// Searches meals by name, keeping only those that belong to [category].
  ///
  /// The API searches the whole database, so the category is filtered here.
  Future<List<Meal>> searchMeals(
    String query, {
    required String category,
  }) async {
    final items = await _getList('search.php', 'meals', {'s': query});
    return _parseMeals(items)
        .where((meal) => meal.category?.toLowerCase() == category.toLowerCase())
        .toList();
  }

  /// Returns the full recipe of the meal with the given [id].
  Future<RecipeDetails> fetchMealDetails(String id) async {
    return _parseRecipe(await _getList('lookup.php', 'meals', {'i': id}));
  }

  /// Returns the full recipe of a random meal.
  Future<RecipeDetails> fetchRandomMeal() async {
    return _parseRecipe(await _getList('random.php', 'meals'));
  }

  List<Meal> _parseMeals(List<Map<String, dynamic>> items) {
    // A meal without an id cannot be opened, so it is left out.
    return items
        .map(Meal.fromJson)
        .where((meal) => meal.id.isNotEmpty)
        .toList();
  }

  RecipeDetails _parseRecipe(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      throw const MealServiceException('This recipe could not be found.');
    }
    return RecipeDetails.fromJson(items.first);
  }

  /// Requests [endpoint] and returns the list of objects stored under [key].
  ///
  /// TheMealDB answers with null instead of an empty list when nothing matches.
  Future<List<Map<String, dynamic>>> _getList(
    String endpoint,
    String key, [
    Map<String, String>? parameters,
  ]) async {
    final uri = Uri.https(_host, '$_basePath/$endpoint', parameters);
    final response = await _get(uri);

    if (response.statusCode != 200) {
      throw MealServiceException(
        'The recipe server returned an error (${response.statusCode}). '
        'Please try again later.',
      );
    }

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic>) {
        final items = data[key];
        return items is List
            ? items.whereType<Map<String, dynamic>>().toList()
            : [];
      }
    } on FormatException {
      // Handled by the exception below.
    }
    throw const MealServiceException(
      'The recipe server sent an unexpected response. Please try again.',
    );
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const MealServiceException(
        'The request took too long. Please try again.',
      );
    } on Exception {
      throw const MealServiceException(
        'Could not reach the recipe server. Check your internet connection.',
      );
    }
  }
}
