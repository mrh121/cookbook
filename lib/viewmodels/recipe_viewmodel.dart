import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/recipe.dart';
import '../models/category.dart';
import '../services/recipe_service.dart';

enum LoadStatus { initial, loading, success, empty, error }

class RecipeState {
  final LoadStatus status;
  final List<Recipe> recipes;
  final String? errorMessage;

  RecipeState({
    this.status = LoadStatus.initial,
    List<Recipe> recipes = const [],
    this.errorMessage,
  }) : recipes = List.unmodifiable(recipes);
}

class RecipeViewModel extends ChangeNotifier {
  final RecipeService _service;

  RecipeViewModel(this._service);

  RecipeState _state = RecipeState();

  RecipeState get state => _state;

  List<Category> _categories = const [];
  List<Category> get categories => _categories;

  LoadStatus _categoryStatus = LoadStatus.initial;
  LoadStatus get categoryStatus => _categoryStatus;

  String? _categoryError;
  String? get categoryError => _categoryError;

  Recipe? _featuredRecipe;
  Recipe? get featuredRecipe => _featuredRecipe;

  LoadStatus _featuredStatus = LoadStatus.initial;
  LoadStatus get featuredStatus => _featuredStatus;

  String? _featuredError;
  String? get featuredError => _featuredError;

  int _requestId = 0;
  bool _disposed = false;

  Future<void> searchRecipes(String query) async {
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      clearResults();
      return;
    }

    await _loadRecipes(() => _service.searchRecipes(trimmedQuery));
  }

  Future<void> searchByIngredient(String ingredient) async {
    final trimmedIngredient = ingredient.trim();

    if (trimmedIngredient.isEmpty) {
      clearResults();
      return;
    }

    await _loadRecipes(
      () => _service.getRecipesByIngredient(
        trimmedIngredient.replaceAll(' ', '_'),
      ),
    );
  }

  Future<void> filterByCategory(String category) async {
    await _loadRecipes(() => _service.getRecipesByCategory(category));
  }

  Future<void> filterByArea(String area) async {
    await _loadRecipes(() => _service.getRecipesByArea(area));
  }

  Future<void> _loadRecipes(Future<List<Recipe>> Function() request) async {
    final requestId = ++_requestId;

    _state = RecipeState(status: LoadStatus.loading);
    _notify();

    try {
      final recipes = await request();

      if (_disposed || requestId != _requestId) {
        return;
      }

      _state = RecipeState(
        status: recipes.isEmpty ? LoadStatus.empty : LoadStatus.success,
        recipes: recipes,
      );
    } catch (_) {
      if (_disposed || requestId != _requestId) {
        return;
      }

      _state = RecipeState(
        status: LoadStatus.error,
        errorMessage: 'Unable to load recipes. Please try again.',
      );
    }

    _notify();
  }

  Future<void> loadCategories() async {
    if (_categoryStatus == LoadStatus.loading) {
      return;
    }

    _categoryStatus = LoadStatus.loading;
    _categoryError = null;
    _notify();

    try {
      final categories = await _service.getCategories();

      if (_disposed) return;

      _categories = List.unmodifiable(categories);

      _categoryStatus = categories.isEmpty
          ? LoadStatus.empty
          : LoadStatus.success;
    } catch (_) {
      if (_disposed) return;

      _categoryStatus = LoadStatus.error;
      _categoryError = 'Unable to load categories. Please try again.';
    }

    _notify();
  }

  Future<void> loadFeaturedRecipe() async {
    if (_featuredStatus == LoadStatus.loading) {
      return;
    }

    _featuredStatus = LoadStatus.loading;
    _featuredError = null;
    _featuredRecipe = null;
    _notify();

    try {
      final recipe = await _service.getRandomRecipe();

      if (_disposed) return;

      _featuredRecipe = recipe;

      _featuredStatus = recipe == null ? LoadStatus.empty : LoadStatus.success;
    } catch (_) {
      if (_disposed) return;

      _featuredStatus = LoadStatus.error;
      _featuredError = 'Unable to load featured recipe.';
    }

    _notify();
  }

  Future<Recipe?> getRecipeDetails(String id) async {
    return await _service.getRecipeById(id);
  }

  void clearResults() {
    _requestId++;
    _state = RecipeState();
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
