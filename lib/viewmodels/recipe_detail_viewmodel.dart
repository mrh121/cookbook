import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';
import 'recipe_viewmodel.dart' show LoadStatus;

class RecipeDetailState {
  final LoadStatus status;
  final Recipe? recipe;
  final String? errorMessage;

  const RecipeDetailState({
    this.status = LoadStatus.initial,
    this.recipe,
    this.errorMessage,
  });
}

class RecipeDetailViewModel extends ChangeNotifier {
  final RecipeService _service;
  final Recipe initialRecipe;

  RecipeDetailViewModel(this._service, this.initialRecipe);

  RecipeDetailState _state = const RecipeDetailState();

  RecipeDetailState get state => _state;

  bool _disposed = false;

  Future<void> loadRecipe() async {
    if (_disposed || _state.status == LoadStatus.loading) {
      return;
    }

    // Use existing recipe details when available.
    if (initialRecipe.ingredients.isNotEmpty &&
        initialRecipe.instructions.isNotEmpty) {
      _state = RecipeDetailState(
        status: LoadStatus.success,
        recipe: initialRecipe,
      );

      _notify();
      return;
    }

    _state = RecipeDetailState(
      status: LoadStatus.loading,
      recipe: initialRecipe,
    );

    _notify();

    try {
      final recipe = await _service.getRecipeById(initialRecipe.id);

      if (_disposed) return;

      _state = RecipeDetailState(
        status: recipe == null ? LoadStatus.empty : LoadStatus.success,
        recipe: recipe,
      );
    } catch (_) {
      if (_disposed) return;

      _state = RecipeDetailState(
        status: LoadStatus.error,
        recipe: initialRecipe,
        errorMessage: 'Unable to load recipe details.',
      );
    }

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
