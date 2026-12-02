import 'package:flutter_test/flutter_test.dart';

import 'package:cookbook/models/recipe.dart';
import 'package:cookbook/services/storage_service.dart';
import 'package:cookbook/viewmodels/cookbook_viewmodel.dart';
import 'package:cookbook/viewmodels/recipe_viewmodel.dart';

class FakeStorageService implements StorageService {
  List<Recipe> savedRecipes = [];

  @override
  Future<List<Recipe>> loadRecipes() async {
    return List.of(savedRecipes);
  }

  @override
  Future<void> saveRecipes(List<Recipe> recipes) async {
    savedRecipes = List.of(recipes);
  }

  @override
  Future<void> clearRecipes() async {
    savedRecipes.clear();
  }
}

void main() {
  late FakeStorageService storage;
  late CookbookViewModel viewModel;
  late Recipe recipe;

  setUp(() {
    storage = FakeStorageService();
    viewModel = CookbookViewModel(storage);

    recipe = Recipe(
      id: '12345',
      name: 'Test Pasta',
      category: 'Pasta',
      area: 'Italian',
      instructions: 'Cook pasta and add tomato sauce.',
      imageUrl: '',
      youtubeUrl: '',
      ingredients: const [
        Ingredient(name: 'Pasta', measure: '200 g'),
        Ingredient(name: 'Tomato sauce', measure: '100 g'),
      ],
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  test('Cookbook initially loads an empty collection', () async {
    expect(viewModel.state.status, LoadStatus.initial);

    await viewModel.loadCookbook();

    expect(viewModel.state.status, LoadStatus.empty);
    expect(viewModel.state.recipes, isEmpty);
    expect(viewModel.state.isSaving, isFalse);
  });

  test('Adding a recipe updates state and storage', () async {
    await viewModel.loadCookbook();

    final success = await viewModel.addRecipe(recipe);

    expect(success, isTrue);
    expect(viewModel.state.status, LoadStatus.success);
    expect(viewModel.state.recipes.length, 1);
    expect(viewModel.isSaved(recipe.id), isTrue);
    expect(storage.savedRecipes.single.id, recipe.id);
    expect(viewModel.state.isSaving, isFalse);
  });

  test('Adding the same recipe does not create duplicates', () async {
    await viewModel.loadCookbook();

    await viewModel.addRecipe(recipe);
    await viewModel.addRecipe(recipe);

    expect(viewModel.state.recipes.length, 1);
    expect(storage.savedRecipes.length, 1);
  });

  test('Removing a recipe updates state and storage', () async {
    await viewModel.loadCookbook();
    await viewModel.addRecipe(recipe);

    final success = await viewModel.removeRecipe(recipe.id);

    expect(success, isTrue);
    expect(viewModel.isSaved(recipe.id), isFalse);
    expect(viewModel.state.recipes, isEmpty);
    expect(viewModel.state.status, LoadStatus.empty);
    expect(storage.savedRecipes, isEmpty);
  });

  test('Saved recipes can be loaded from storage', () async {
    await storage.saveRecipes([recipe]);

    await viewModel.loadCookbook();

    expect(viewModel.state.status, LoadStatus.success);
    expect(viewModel.state.recipes.length, 1);
    expect(viewModel.isSaved(recipe.id), isTrue);
    expect(viewModel.state.recipes.single.instructions, recipe.instructions);
  });
}
