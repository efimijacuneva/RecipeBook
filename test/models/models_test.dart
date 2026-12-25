import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_book/models/category.dart';
import 'package:recipe_book/models/meal.dart';
import 'package:recipe_book/models/recipe_details.dart';

void main() {
  test('Category removes citation marks and line breaks', () {
    final category = Category.fromJson({
      'idCategory': '1',
      'strCategory': 'Beef',
      'strCategoryThumb': 'https://example.com/beef.png',
      'strCategoryDescription': 'Meat from cattle.[1]\r\n\r\nVery popular.[2]',
    });

    expect(category.name, 'Beef');
    expect(category.description, 'Meat from cattle. Very popular.');
  });

  test('Meal handles missing fields', () {
    final meal = Meal.fromJson({'idMeal': '7', 'strMealThumb': null});

    expect(meal.id, '7');
    expect(meal.name, 'Unnamed meal');
    expect(meal.thumbnailUrl, isEmpty);
    expect(meal.category, isNull);
  });

  group('RecipeDetails', () {
    test('reads all 20 ingredients', () {
      final recipe = RecipeDetails.fromJson({
        for (var i = 1; i <= 20; i++) ...{
          'strIngredient$i': 'Ingredient $i',
          'strMeasure$i': '$i g',
        },
      });

      expect(recipe.ingredients, hasLength(20));
      expect(recipe.ingredients.last.name, 'Ingredient 20');
      expect(recipe.ingredients.last.measure, '20 g');
    });

    test('skips blank ingredients and keeps the measures aligned', () {
      final recipe = RecipeDetails.fromJson({
        'strIngredient1': 'Salt',
        'strMeasure1': ' ',
        'strIngredient2': '',
        'strMeasure2': '1 cup',
        'strIngredient3': null,
        'strIngredient4': ' Rice ',
        'strMeasure4': '3 cups',
      });

      expect(recipe.ingredients.map((item) => item.name), ['Salt', 'Rice']);
      expect(recipe.ingredients.map((item) => item.measure), [null, '3 cups']);
    });

    test('splits the instructions into paragraphs', () {
      final recipe = RecipeDetails.fromJson({
        'strInstructions': 'step 1\r\nBoil.\r\n\r\nstep 2\r\nServe.\r\n',
      });

      expect(recipe.instructions, ['step 1', 'Boil.', 'step 2', 'Serve.']);
    });

    test('uses the country when the area is missing', () {
      final recipe = RecipeDetails.fromJson({
        'strArea': null,
        'strCountry': 'Brazil',
      });

      expect(recipe.area, 'Brazil');
    });

    test('accepts only web addresses as the YouTube link', () {
      Uri? parse(String? url) =>
          RecipeDetails.fromJson({'strYoutube': url}).youtubeUrl;

      expect(parse('https://www.youtube.com/watch?v=abc'), isNotNull);
      expect(parse(null), isNull);
      expect(parse('  '), isNull);
      expect(parse('not a link'), isNull);
      expect(parse('javascript:alert(1)'), isNull);
    });
  });
}
