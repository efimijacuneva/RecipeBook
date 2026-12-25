import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_service.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';
import 'meals_screen.dart';
import 'recipe_detail_screen.dart';

/// The main screen: all food categories, with search and a random recipe.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, required this.mealService});

  final MealService mealService;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Category> _categories = [];
  String _query = '';
  String? _errorMessage;
  bool _isLoading = true;
  bool _isLoadingRandom = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Category> get _filteredCategories {
    final query = _query.toLowerCase();
    return _categories
        .where((category) => category.name.toLowerCase().contains(query))
        .toList();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await widget.mealService.fetchCategories();
      if (!mounted) return;
      setState(() => _categories = categories);
    } on MealServiceException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openCategory(Category category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MealsScreen(
          mealService: widget.mealService,
          category: category.name,
        ),
      ),
    );
  }

  Future<void> _openRandomRecipe() async {
    setState(() => _isLoadingRandom = true);

    try {
      final recipe = await widget.mealService.fetchRandomMeal();
      // Ignore the result if the user opened another screen in the meantime.
      if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => RecipeDetailScreen(
            mealService: widget.mealService,
            mealId: recipe.id,
            initialRecipe: recipe,
          ),
        ),
      );
    } on MealServiceException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isLoadingRandom = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text.rich(
          TextSpan(
            text: 'Recipe',
            children: [
              TextSpan(
                text: 'Book',
                style: TextStyle(color: AppColors.accent),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: 'Random recipe',
              child: FilledButton.icon(
                onPressed: _isLoadingRandom ? null : _openRandomRecipe,
                icon: _isLoadingRandom
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Icon(Icons.shuffle_rounded, size: 18),
                label: const Text('Random'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  disabledBackgroundColor: AppColors.accentSoft,
                  disabledForegroundColor: AppColors.accent,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.screenPadding,
                4,
                AppTheme.screenPadding,
                8,
              ),
              child: SearchField(
                controller: _searchController,
                hintText: 'Search categories',
                onChanged: (value) => setState(() => _query = value.trim()),
              ),
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) return const LoadingView();

    final errorMessage = _errorMessage;
    if (errorMessage != null) {
      return ErrorView(message: errorMessage, onRetry: _loadCategories);
    }

    final categories = _filteredCategories;
    if (categories.isEmpty) {
      return EmptyView(
        title: 'No categories found',
        message: _query.isEmpty
            ? 'There are no categories to show right now.'
            : 'No category matches "$_query". Try another name.',
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        8,
        AppTheme.screenPadding,
        AppTheme.screenPadding + MediaQuery.paddingOf(context).bottom,
      ),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 520,
        // Cards grow with the system text size so the text always fits.
        mainAxisExtent: 40 + MediaQuery.textScalerOf(context).scale(88),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          category: category,
          onTap: () => _openCategory(category),
        );
      },
    );
  }
}
