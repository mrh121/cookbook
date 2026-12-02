import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:cookbook/main.dart';
import 'package:cookbook/models/category.dart';
import 'package:cookbook/models/recipe.dart';
import 'package:cookbook/services/recipe_service.dart';
import 'package:cookbook/services/storage_service.dart';
import 'package:cookbook/viewmodels/recipe_viewmodel.dart';
import 'package:cookbook/viewmodels/cookbook_viewmodel.dart';
import 'package:cookbook/widgets/state_widgets.dart';

// Fake API service to avoid real network requests.
class FakeRecipeService extends RecipeService {
  FakeRecipeService()
    : super(
        client: MockClient((_) async => http.Response('{"meals": null}', 200)),
      );

  @override
  Future<List<Category>> getCategories() async {
    return [];
  }

  @override
  Future<Recipe?> getRandomRecipe() async {
    return null;
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    return [];
  }
}

// Fake storage service that does not initialize SharedPreferences.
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

// Build the application with isolated test dependencies.
Future<void> pumpCookbookApp(WidgetTester tester) async {
  final recipeService = FakeRecipeService();
  final storageService = FakeStorageService();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<RecipeService>(
          create: (_) => recipeService,
          dispose: (_, service) => service.dispose(),
        ),
        Provider<StorageService>.value(value: storageService),
        ChangeNotifierProvider<RecipeViewModel>(
          create: (_) => RecipeViewModel(recipeService)
            ..loadCategories()
            ..loadFeaturedRecipe(),
        ),
        ChangeNotifierProvider<CookbookViewModel>(
          create: (_) => CookbookViewModel(storageService)..loadCookbook(),
        ),
      ],
      child: const CookbookApp(),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  // Widget Test 1: Bottom navigation.
  testWidgets('Bottom navigation switches between application screens', (
    WidgetTester tester,
  ) async {
    await pumpCookbookApp(tester);

    expect(find.widgetWithText(AppBar, 'Cookbook'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Search'));

    await tester.pumpAndSettle();

    expect(find.text('Find your next meal'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Cookbook'));

    await tester.pumpAndSettle();

    expect(find.text('Your favorite recipes'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Discover'));

    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Cookbook'), findsOneWidget);
  });

  // Widget Test 2: Empty search results.
  testWidgets('Recipe search displays an empty results state', (
    WidgetTester tester,
  ) async {
    await pumpCookbookApp(tester);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Search'));

    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'nonexistentrecipe');

    await tester.pumpAndSettle();

    final searchButton = find.widgetWithText(FilledButton, 'Search');

    await tester.ensureVisible(searchButton);
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(searchButton).onPressed, isNotNull);

    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    final viewModel = Provider.of<RecipeViewModel>(
      tester.element(find.byType(MainNavigation)),
      listen: false,
    );

    expect(viewModel.state.status, LoadStatus.empty);
    expect(viewModel.state.recipes, isEmpty);

    final emptyState = find.byWidgetPredicate(
      (widget) => widget is EmptyState && widget.title == 'No recipes found',
      skipOffstage: false,
    );

    expect(emptyState, findsOneWidget);

    await tester.ensureVisible(emptyState);
    await tester.pumpAndSettle();

    expect(
      tester.widget<EmptyState>(emptyState).message,
      'Try a different recipe name or ingredient.',
    );

    expect(find.text('No recipes found').hitTestable(), findsOneWidget);
  });

  // Widget Test 3: Empty cookbook.
  testWidgets('Cookbook displays an empty state when no recipes are saved', (
    WidgetTester tester,
  ) async {
    await pumpCookbookApp(tester);

    await tester.tap(find.widgetWithText(NavigationDestination, 'Cookbook'));

    await tester.pumpAndSettle();

    expect(find.text('Your favorite recipes'), findsOneWidget);

    final cookbook = Provider.of<CookbookViewModel>(
      tester.element(find.byType(MainNavigation)),
      listen: false,
    );

    expect(cookbook.state.recipes, isEmpty);
    expect(cookbook.state.status, LoadStatus.empty);
  });
}
