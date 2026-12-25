import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/recipe_details.dart';
import '../services/meal_service.dart';
import '../theme/app_theme.dart';
import '../widgets/food_image.dart';
import '../widgets/status_views.dart';

/// Shows the complete recipe of one meal.
class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.mealService,
    required this.mealId,
    this.initialRecipe,
  });

  final MealService mealService;
  final String mealId;

  /// An already loaded recipe. When given, no request is made.
  final RecipeDetails? initialRecipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  static const double _sheetRadius = 28;

  RecipeDetails? _recipe;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _recipe = widget.initialRecipe;
    if (_recipe == null) _loadRecipe();
  }

  Future<void> _loadRecipe() async {
    setState(() => _errorMessage = null);

    try {
      final recipe = await widget.mealService.fetchMealDetails(widget.mealId);
      if (!mounted) return;
      setState(() => _recipe = recipe);
    } on MealServiceException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    }
  }

  Future<void> _openYoutube(Uri url) async {
    var opened = false;
    try {
      opened = await launchUrl(url, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }

    if (opened || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('The video could not be opened.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    if (recipe != null) return Scaffold(body: _buildRecipe(recipe));

    final errorMessage = _errorMessage;
    return Scaffold(
      appBar: AppBar(),
      body: errorMessage == null
          ? const LoadingView()
          : ErrorView(message: errorMessage, onRetry: _loadRecipe),
    );
  }

  Widget _buildRecipe(RecipeDetails recipe) {
    final screenSize = MediaQuery.sizeOf(context);
    // A whole number avoids a thin gap between the photo and the page.
    final imageHeight = min(
      screenSize.width * 0.95,
      screenSize.height * 0.5,
    ).floorToDouble();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: imageHeight,
          leading: Center(
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.text,
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: FoodImage(url: recipe.imageUrl),
          ),
          // The rounded top of the page, overlapping the photo.
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(_sheetRadius),
            child: SizedBox(
              height: _sheetRadius,
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  // Covers the same gap on screens with uneven pixel ratios.
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.background,
                      offset: Offset(0, 1),
                    ),
                  ],
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(_sheetRadius),
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: _buildRecipeContent(recipe),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecipeContent(RecipeDetails recipe) {
    final textTheme = Theme.of(context).textTheme;
    final category = recipe.category;
    final area = recipe.area;
    final youtubeUrl = recipe.youtubeUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(recipe.name, style: textTheme.headlineMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (category != null)
              _InfoTag(icon: Icons.restaurant_menu_rounded, label: category),
            if (area != null) _InfoTag(icon: Icons.public_rounded, label: area),
          ],
        ),
        if (youtubeUrl != null) ...[
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => _openYoutube(youtubeUrl),
            icon: const Icon(Icons.play_circle_outline_rounded),
            label: const Text('Watch on YouTube'),
          ),
        ],
        const SizedBox(height: 28),
        Text('Ingredients', style: textTheme.titleLarge),
        const SizedBox(height: 12),
        if (recipe.ingredients.isEmpty)
          Text('No ingredients are listed.', style: textTheme.bodyMedium)
        else
          _IngredientList(ingredients: recipe.ingredients),
        const SizedBox(height: 28),
        Text('Instructions', style: textTheme.titleLarge),
        const SizedBox(height: 12),
        if (recipe.instructions.isEmpty)
          Text('No instructions are available.', style: textTheme.bodyMedium)
        else
          for (final paragraph in recipe.instructions)
            _InstructionParagraph(text: paragraph),
      ],
    );
  }
}

/// A small label for the category or cuisine.
class _InfoTag extends StatelessWidget {
  const _InfoTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.accent),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}

class _IngredientList extends StatelessWidget {
  const _IngredientList({required this.ingredients});

  final List<Ingredient> ingredients;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Column(
        children: [
          for (final (index, ingredient) in ingredients.indexed) ...[
            if (index > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: Text(ingredient.name, style: textTheme.titleSmall),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(
                      ingredient.measure ?? '',
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.accent,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One paragraph of the instructions.
///
/// Many recipes put "step 1" on its own line; those lines become headings.
class _InstructionParagraph extends StatelessWidget {
  const _InstructionParagraph({required this.text});

  static final RegExp _stepPattern = RegExp(
    r'^step\s*(\d+)\W*$',
    caseSensitive: false,
  );

  final String text;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final stepNumber = _stepPattern.firstMatch(text)?.group(1);

    if (stepNumber != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 4),
        child: Text(
          'Step $stepNumber',
          style: textTheme.titleMedium?.copyWith(color: AppColors.accent),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(text, style: textTheme.bodyLarge),
    );
  }
}
