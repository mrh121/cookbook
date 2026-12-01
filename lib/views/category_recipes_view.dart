import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/recipe_service.dart';
import '../viewmodels/recipe_viewmodel.dart';
import '../widgets/swipeable_recipe_card.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_view.dart';

class CategoryRecipesView extends StatelessWidget {
  final String categoryName;

  const CategoryRecipesView({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          RecipeViewModel(context.read<RecipeService>())
            ..filterByCategory(categoryName),
      child: _CategoryRecipesContent(categoryName: categoryName),
    );
  }
}

class _CategoryRecipesContent extends StatelessWidget {
  final String categoryName;

  const _CategoryRecipesContent({required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipeViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text('$categoryName Recipes')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildResults(context, viewModel),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, RecipeViewModel viewModel) {
    final state = viewModel.state;

    switch (state.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return LoadingState(message: 'Loading $categoryName recipes...');

      case LoadStatus.error:
        return ErrorState(
          message: state.errorMessage ?? 'Unable to load recipes.',
          onRetry: () => viewModel.filterByCategory(categoryName),
        );

      case LoadStatus.empty:
        return const EmptyState(
          icon: Icons.restaurant_menu,
          title: 'No recipes found',
          message: 'There are no recipes in this category.',
        );

      case LoadStatus.success:
        return LayoutBuilder(
          builder: (context, constraints) {
            final theme = Theme.of(context);

            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

            final availableWidth = constraints.maxWidth / textScale;

            final columns = availableWidth >= 800
                ? 3
                : availableWidth >= 500
                ? 2
                : 1;

            final cardWidth =
                (constraints.maxWidth - (columns - 1) * 12) / columns;

            return RefreshIndicator(
              onRefresh: () => viewModel.filterByCategory(categoryName),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        '${state.recipes.length} '
                        '${state.recipes.length == 1 ? 'recipe' : 'recipes'} found',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Swipe right to save a recipe or tap its bookmark.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: state.recipes.map((recipe) {
                        final heroTag = 'category-$categoryName-${recipe.id}';

                        return SizedBox(
                          key: ValueKey(recipe.id),
                          width: cardWidth,
                          child: SwipeableRecipeCard(
                            recipe: recipe,
                            heroTag: heroTag,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RecipeDetailView(
                                    recipe: recipe,
                                    heroTag: heroTag,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
    }
  }
}
