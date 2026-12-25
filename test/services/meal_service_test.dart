import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipe_book/services/meal_service.dart';

void main() {
  late Uri requestedUri;

  MealService serviceReturning(String body, {int statusCode = 200}) {
    return MealService(
      client: MockClient((request) async {
        requestedUri = request.url;
        return http.Response.bytes(utf8.encode(body), statusCode);
      }),
    );
  }

  Matcher throwsMessage(String text) => throwsA(
    isA<MealServiceException>().having(
      (error) => error.message,
      'message',
      contains(text),
    ),
  );

  const baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  test('fetchCategories requests and parses categories', () async {
    final service = serviceReturning(
      '{"categories":[{"idCategory":"1","strCategory":"Beef"},{}]}',
    );

    final categories = await service.fetchCategories();

    expect('$requestedUri', '$baseUrl/categories.php');
    expect(categories.single.name, 'Beef');
  });

  test('fetchMealsByCategory sends the category and decodes UTF-8', () async {
    final service = serviceReturning(
      '{"meals":[{"idMeal":"1","strMeal":"Crème Brûlée"}]}',
    );

    final meals = await service.fetchMealsByCategory('Dessert');

    expect('$requestedUri', '$baseUrl/filter.php?c=Dessert');
    expect(meals.single.name, 'Crème Brûlée');
  });

  test('searchMeals keeps only meals from the selected category', () async {
    final service = serviceReturning(
      '{"meals":['
      '{"idMeal":"1","strMeal":"Fish pie","strCategory":"Seafood"},'
      '{"idMeal":"2","strMeal":"Apple pie","strCategory":"Dessert"},'
      '{"idMeal":"3","strMeal":"Mystery pie","strCategory":null}]}',
    );

    final meals = await service.searchMeals('pie & chips', category: 'Seafood');

    expect(requestedUri.path, endsWith('/search.php'));
    expect(requestedUri.queryParameters, {'s': 'pie & chips'});
    expect(meals.single.name, 'Fish pie');
  });

  test('a null meal list becomes an empty list', () async {
    final service = serviceReturning('{"meals":null}');

    expect(await service.fetchMealsByCategory('None'), isEmpty);
    expect(await service.searchMeals('zzz', category: 'Beef'), isEmpty);
  });

  test('fetchMealDetails looks the meal up by id', () async {
    final service = serviceReturning(
      '{"meals":[{"idMeal":"52772","strMeal":"Teriyaki"}]}',
    );

    final recipe = await service.fetchMealDetails('52772');

    expect('$requestedUri', '$baseUrl/lookup.php?i=52772');
    expect(recipe.name, 'Teriyaki');
  });

  test('fetchRandomMeal uses the random endpoint', () async {
    final service = serviceReturning(
      '{"meals":[{"idMeal":"5","strMeal":"Surprise"}]}',
    );

    expect((await service.fetchRandomMeal()).id, '5');
    expect('$requestedUri', '$baseUrl/random.php');
  });

  test('reports missing recipes, server errors and invalid JSON', () {
    expect(
      serviceReturning('{"meals":null}').fetchMealDetails('1'),
      throwsMessage('could not be found'),
    );
    expect(
      serviceReturning('', statusCode: 500).fetchCategories(),
      throwsMessage('500'),
    );
    expect(
      serviceReturning('<html>').fetchCategories(),
      throwsMessage('unexpected response'),
    );
  });

  test('reports network failures', () {
    final service = MealService(
      client: MockClient((_) => throw http.ClientException('offline')),
    );

    expect(service.fetchRandomMeal(), throwsMessage('internet connection'));
  });
}
