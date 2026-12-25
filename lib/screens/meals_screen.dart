import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';
import '../theme/app_theme.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';
import 'recipe_detail_screen.dart';

/// Shows the meals of one category and lets the user search within it.
class MealsScreen extends StatefulWidget {
  const MealsScreen({
    super.key,
    required this.mealService,
    required this.category,
  });

  final MealService mealService;
  final String category;

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  /// How long to wait after the last keystroke before calling the API.
  static const Duration _searchDelay = Duration(milliseconds: 450);

  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer;

  /// The full category list, kept so clearing the search needs no request.
  List<Meal>? _categoryMeals;
  List<Meal> _visibleMeals = [];
  String _query = '';
  String? _errorMessage;
  bool _isLoading = true;

  /// Identifies the newest request, so that late answers to older ones are
  /// not shown.
  int _latestRequest = 0;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    final query = value.trim();
    if (query == _query) return;

    _query = query;
    _searchTimer?.cancel();
    if (query.isEmpty) {
      _loadMeals();
    } else {
      _searchTimer = Timer(_searchDelay, _loadMeals);
    }
  }

  /// Loads the search results, or the whole category if there is no query.
  Future<void> _loadMeals() async {
    final request = ++_latestRequest;
    final query = _query;
    final savedMeals = _categoryMeals;

    if (query.isEmpty && savedMeals != null) {
      setState(() {
        _visibleMeals = savedMeals;
        _errorMessage = null;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    List<Meal> meals = [];
    String? errorMessage;
    try {
      if (query.isEmpty) {
        meals = await widget.mealService.fetchMealsByCategory(widget.category);
        _categoryMeals = meals;
      } else {
        meals = await widget.mealService.searchMeals(
          query,
          category: widget.category,
        );
      }
    } on MealServiceException catch (error) {
      errorMessage = error.message;
    }

    if (!mounted || request != _latestRequest) return;
    setState(() {
      _visibleMeals = meals;
      _errorMessage = errorMessage;
      _isLoading = false;
    });
  }

  void _openMeal(Meal meal) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailScreen(
          mealService: widget.mealService,
          mealId: meal.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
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
                hintText: 'Search in ${widget.category}',
                onChanged: _onSearchChanged,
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
      return ErrorView(message: errorMessage, onRetry: _loadMeals);
    }

    if (_visibleMeals.isEmpty) {
      return EmptyView(
        title: 'No meals found',
        message: _query.isEmpty
            ? 'There are no meals in this category yet.'
            : 'No meal in ${widget.category} matches your search.',
      );
    }

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        AppTheme.screenPadding,
        8,
        AppTheme.screenPadding,
        AppTheme.screenPadding + MediaQuery.paddingOf(context).bottom,
      ),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        childAspectRatio: 0.78,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
      ),
      itemCount: _visibleMeals.length,
      itemBuilder: (context, index) {
        final meal = _visibleMeals[index];
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}
