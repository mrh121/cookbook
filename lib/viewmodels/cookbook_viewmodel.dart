import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/recipe.dart';
import '../services/storage_service.dart';
import '../services/recipe_service.dart';
import 'recipe_viewmodel.dart' show LoadStatus;

class CookbookState {
  final LoadStatus status;
  final List<Recipe> recipes;
  final String? errorMessage;
  final bool isSaving;

  CookbookState({
    this.status = LoadStatus.initial,
    List<Recipe> recipes = const [],
    this.errorMessage,
    this.isSaving = false,
  }) : recipes = List.unmodifiable(recipes);
}

class CookbookViewModel extends ChangeNotifier {
  final StorageService _storage;

  CookbookViewModel(this._storage);

  CookbookState _state = CookbookState();

  CookbookState get state => _state;

  bool _disposed = false;

  bool isSaved(String recipeId) {
    return _state.recipes.any((recipe) => recipe.id == recipeId);
  }

  Future<void> loadCookbook() async {
    if (_disposed || _state.status == LoadStatus.loading || _state.isSaving) {
      return;
    }

    _state = CookbookState(status: LoadStatus.loading, recipes: _state.recipes);

    _notify();

    try {
      final recipes = await _storage.loadRecipes();

      if (_disposed) return;

      _state = CookbookState(
        status: recipes.isEmpty ? LoadStatus.empty : LoadStatus.success,
        recipes: recipes,
      );
    } catch (_) {
      if (_disposed) return;

      _state = CookbookState(
        status: LoadStatus.error,
        recipes: _state.recipes,
        errorMessage: 'Unable to load your cookbook.',
      );
    }

    _notify();
  }

  Future<bool> saveCompleteRecipe(Recipe recipe, RecipeService service) async {
    if (!_canEdit) return false;

    if (isSaved(recipe.id)) return true;

    return _saveChanges(() async {
      Recipe completeRecipe = recipe;

      if (recipe.ingredients.isEmpty || recipe.instructions.trim().isEmpty) {
        final result = await service.getRecipeById(recipe.id);

        if (result == null) {
          throw StateError('Recipe details unavailable.');
        }

        completeRecipe = result;
      }

      if (completeRecipe.ingredients.isEmpty ||
          completeRecipe.instructions.trim().isEmpty) {
        throw StateError('Recipe information is incomplete.');
      }

      return [..._state.recipes, completeRecipe];
    });
  }

  Future<bool> addRecipe(Recipe recipe) async {
    if (!_canEdit) return false;

    if (isSaved(recipe.id)) return true;

    if (recipe.ingredients.isEmpty || recipe.instructions.trim().isEmpty) {
      return false;
    }

    return _saveChanges(() async {
      return [..._state.recipes, recipe];
    });
  }

  Future<bool> removeRecipe(String recipeId) async {
    if (!_canEdit) return false;

    if (!isSaved(recipeId)) return true;

    return _saveChanges(() async {
      return _state.recipes.where((recipe) => recipe.id != recipeId).toList();
    });
  }

  Future<bool> toggleRecipe(Recipe recipe) async {
    if (isSaved(recipe.id)) {
      return removeRecipe(recipe.id);
    }

    return addRecipe(recipe);
  }

  bool get _canEdit =>
      !_disposed &&
      !_state.isSaving &&
      (_state.status == LoadStatus.success ||
          _state.status == LoadStatus.empty);

  Future<bool> _saveChanges(
    Future<List<Recipe>> Function() prepareRecipes,
  ) async {
    if (!_canEdit) return false;

    final previousRecipes = _state.recipes;

    _state = CookbookState(
      status: _state.status,
      recipes: previousRecipes,
      isSaving: true,
    );

    _notify();

    try {
      final updatedRecipes = await prepareRecipes();

      if (_disposed) return false;

      await _storage.saveRecipes(updatedRecipes);

      if (_disposed) return false;

      _state = CookbookState(
        status: updatedRecipes.isEmpty ? LoadStatus.empty : LoadStatus.success,
        recipes: updatedRecipes,
      );

      _notify();

      return true;
    } catch (_) {
      if (_disposed) return false;

      _state = CookbookState(
        status: previousRecipes.isEmpty ? LoadStatus.empty : LoadStatus.success,
        recipes: previousRecipes,
        errorMessage: 'Unable to save cookbook changes.',
      );

      _notify();

      return false;
    }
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
