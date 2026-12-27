# RecipeBook

RecipeBook is a Flutter app for discovering recipes. Browse food categories, find meals, and read complete recipes with ingredients, instructions and video links. All recipe data comes from the public [TheMealDB](https://www.themealdb.com/) API.

## Features

- **Categories:** browse all food categories and filter them by name.
- **Meals:** view the meals of a category in a responsive grid and search within that category.
- **Recipe details:** see a large photo, category, cuisine, ingredients with measurements, instructions and a YouTube link when one is available.
- **Random recipe:** open a random recipe from the app bar.
- **Clear feedback:** loading, empty and error states, with a retry option when loading fails.

## Technologies

- [Flutter](https://flutter.dev/) and Dart
- Material 3, through [`material_ui`](https://pub.dev/packages/material_ui)
- [`http`](https://pub.dev/packages/http) for API requests
- [`url_launcher`](https://pub.dev/packages/url_launcher) for opening YouTube links

## API

The app uses [TheMealDB API](https://www.themealdb.com/api.php). The base URL is `https://www.themealdb.com/api/json/v1/1/`, and no separate API key is needed.

| Endpoint | Purpose |
| --- | --- |
| `categories.php` | List all categories |
| `filter.php?c={category}` | List the meals in a category |
| `search.php?s={query}` | Search meals by name |
| `lookup.php?i={id}` | Get a complete recipe |
| `random.php` | Get a random recipe |

The search endpoint covers the whole database, so the app keeps only the results that belong to the selected category.

## Project structure

```text
lib/
├── main.dart    # App entry point
├── models/      # Category, meal and recipe data, with JSON parsing
├── screens/     # Categories, meals and recipe details screens
├── services/    # MealService, which makes all API requests
├── theme/       # Colors, text styles and component styles
└── widgets/     # Reusable cards, search field, images and status views
test/            # Model, service and navigation tests
```

## Getting started

You need the Flutter SDK with Dart 3.14.3 or newer, a connected device or emulator, and an internet connection.

```bash
flutter pub get
flutter run
```

To check the code and run the tests:

```bash
flutter analyze
flutter test
```

## Screenshots

| Categories | Meals | Recipe details |
| --- | --- | --- |
| ![Categories screen](screenshots/categories.png) | ![Meals screen](screenshots/meals.png) | ![Recipe details screen](screenshots/recipe_details.png) |

| Category search | Meal search | Instructions |
| --- | --- | --- |
| ![Searching categories](screenshots/category_search.png) | ![Searching meals in a category](screenshots/meal_search.png) | ![Recipe instructions](screenshots/instructions.png) |
