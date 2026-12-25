import 'package:material_ui/material_ui.dart';

import 'screens/categories_screen.dart';
import 'services/meal_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(RecipeBookApp(mealService: MealService()));
}

class RecipeBookApp extends StatelessWidget {
  const RecipeBookApp({super.key, required this.mealService});

  final MealService mealService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RecipeBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: CategoriesScreen(mealService: mealService),
    );
  }
}
