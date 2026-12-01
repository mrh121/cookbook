import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/cookbook_viewmodel.dart';
import '../viewmodels/recipe_viewmodel.dart';
import '../widgets/swipeable_recipe_card.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_view.dart';

class CookbookView extends StatelessWidget {
  const CookbookView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CookbookViewModel>();
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Your favorite recipes',
                  style: theme.textTheme.headlineMedium,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Keep all your favorite meals in one place.',
                style: theme.textTheme.bodyLarge,
              ),

              const SizedBox(height: 24),

              _buildCookbook(context, viewModel),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCookbook(BuildContext context, CookbookViewModel viewModel) {
    final state = viewModel.state;

    switch (state.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingState(message: 'Loading your cookbook...');

      case LoadStatus.error:
        return ErrorState(
          message: state.errorMessage ?? 'Unable to load your cookbook.',
          onRetry: viewModel.loadCookbook,
        );

      case LoadStatus.empty:
        return const EmptyState(
          icon: Icons.bookmark_border,
          title: 'Your cookbook is empty',
          message: 'Save recipes you love and find them here anytime.',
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

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    '${state.recipes.length} saved '
                    '${state.recipes.length == 1 ? 'recipe' : 'recipes'}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Swipe left or tap the bookmark to remove a recipe.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: state.recipes.map((recipe) {
                    return SizedBox(
                      key: ValueKey(recipe.id),
                      width: cardWidth,
                      child: SwipeableRecipeCard(
                        recipe: recipe,
                        heroTag: 'cookbook-${recipe.id}',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailView(
                                recipe: recipe,
                                heroTag: 'cookbook-${recipe.id}',
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ],
            );
          },
        );
    }
  }
}
