import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:recipe_book/main.dart';
import 'package:recipe_book/services/meal_service.dart';

/// Test responses, keyed by endpoint.
const Map<String, Object?> _responses = {
  'categories.php': {
    'categories': [
      {'strCategory': 'Beef', 'strCategoryDescription': 'Meat from cattle'},
      {'strCategory': 'Seafood', 'strCategoryDescription': 'Food from the sea'},
    ],
  },
  'filter.php': {
    'meals': [
      {'idMeal': '1', 'strMeal': 'Baked salmon'},
      {'idMeal': '2', 'strMeal': 'Tuna salad'},
    ],
  },
  'search.php': {
    'meals': [
      {'idMeal': '2', 'strMeal': 'Tuna salad', 'strCategory': 'Seafood'},
      {'idMeal': '9', 'strMeal': 'Tuna pasta', 'strCategory': 'Pasta'},
    ],
  },
  'lookup.php': {
    'meals': [
      {
        'idMeal': '1',
        'strMeal': 'Baked salmon',
        'strCategory': 'Seafood',
        'strArea': 'British',
        'strInstructions': 'step 1\r\nBake it.',
        'strIngredient1': 'Salmon',
        'strMeasure1': '2 fillets',
        'strYoutube': 'https://www.youtube.com/watch?v=abc',
      },
    ],
  },
  'random.php': {
    'meals': [
      {'idMeal': '5', 'strMeal': 'Surprise stew', 'strYoutube': ''},
    ],
  },
};

void main() {
  late List<String> requests;
  late bool isOffline;

  setUp(() {
    requests = [];
    isOffline = false;
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final client = MockClient((request) async {
      final endpoint = request.url.pathSegments.last;
      requests.add(endpoint);
      if (isOffline) throw http.ClientException('offline');
      return http.Response(jsonEncode(_responses[endpoint]), 200);
    });
    await tester.pumpWidget(
      RecipeBookApp(mealService: MealService(client: client)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('categories are filtered locally', (tester) async {
    await pumpApp(tester);
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('Food from the sea'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'SEA');
    await tester.pump();
    expect(find.text('Beef'), findsNothing);
    expect(find.text('Seafood'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('No categories found'), findsOneWidget);
    expect(requests, ['categories.php']);
  });

  testWidgets('opens a category, searches it and shows a recipe', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Baked salmon'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'tuna');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Tuna salad'), findsOneWidget);
    expect(find.bySemanticsLabel('Tuna pasta'), findsNothing);
    expect(find.bySemanticsLabel('Baked salmon'), findsNothing);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Baked salmon'), findsOneWidget);
    // Clearing the search reuses the list that was already loaded.
    expect(requests.where((endpoint) => endpoint == 'filter.php').length, 1);

    await tester.tap(find.bySemanticsLabel('Baked salmon'));
    await tester.pumpAndSettle();
    expect(find.text('British'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Bake it.'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('2 fillets'), findsOneWidget);
    expect(find.text('Step 1'), findsOneWidget);
  });

  testWidgets('the random button opens a recipe from the API', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Random recipe'));
    await tester.pumpAndSettle();

    expect(find.text('Surprise stew'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsNothing);
    expect(requests, ['categories.php', 'random.php']);
  });

  testWidgets('a failed request can be retried', (tester) async {
    isOffline = true;
    await pumpApp(tester);
    expect(find.text('Something went wrong'), findsOneWidget);

    isOffline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsOneWidget);
  });

  testWidgets('a failed random request shows a message', (tester) async {
    await pumpApp(tester);
    isOffline = true;
    await tester.tap(find.byTooltip('Random recipe'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Beef'), findsOneWidget);
  });

  testWidgets('layouts fit a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Any overflow makes the test fail.
    await pumpApp(tester);
    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Baked salmon'));
    await tester.pumpAndSettle();
    expect(find.text('Baked salmon'), findsOneWidget);
  });
}
