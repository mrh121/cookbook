import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/recipe_viewmodel.dart';
import '../widgets/swipeable_recipe_card.dart';
import '../widgets/category_card.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_view.dart';
import 'category_recipes_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipeViewModel>();
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          viewModel.loadFeaturedRecipe(),
          viewModel.loadCategories(),
        ]);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'What are we cooking today?',
                    style: theme.textTheme.headlineLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Discover new recipes and find your next favorite meal.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 28),

                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Featured Recipe',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Discover another recipe',
                      onPressed: viewModel.featuredStatus == LoadStatus.loading
                          ? null
                          : viewModel.loadFeaturedRecipe,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                Text(
                  'Swipe right to save a recipe or tap its bookmark.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 12),

                _buildFeaturedRecipe(viewModel),

                const SizedBox(height: 32),

                Semantics(
                  header: true,
                  child: Text(
                    'Browse Categories',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Find something for every craving.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),

                _buildCategories(viewModel),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedRecipe(RecipeViewModel viewModel) {
    switch (viewModel.featuredStatus) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingState(message: 'Finding a featured recipe...');

      case LoadStatus.error:
        return ErrorState(
          message: viewModel.featuredError ?? 'Unable to load featured recipe.',
          onRetry: viewModel.loadFeaturedRecipe,
        );

      case LoadStatus.empty:
        return const EmptyState(
          icon: Icons.restaurant_menu,
          title: 'No featured recipe',
          message: 'Try refreshing to discover another meal.',
        );

      case LoadStatus.success:
        final recipe = viewModel.featuredRecipe!;

        return LayoutBuilder(
          builder: (context, constraints) {
            return SwipeableRecipeCard(
              key: ValueKey(recipe.id),
              recipe: recipe,
              heroTag: 'featured-${recipe.id}',
              imageAspectRatio: constraints.maxWidth >= 600 ? 3 / 1 : 4 / 3,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailView(
                      recipe: recipe,
                      heroTag: 'featured-${recipe.id}',
                    ),
                  ),
                );
              },
            );
          },
        );
    }
  }

  Widget _buildCategories(RecipeViewModel viewModel) {
    switch (viewModel.categoryStatus) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingState(message: 'Loading categories...');

      case LoadStatus.error:
        return ErrorState(
          message: viewModel.categoryError ?? 'Unable to load categories.',
          onRetry: viewModel.loadCategories,
        );

      case LoadStatus.empty:
        return const EmptyState(
          icon: Icons.category_outlined,
          title: 'No categories available',
          message: 'Pull down to refresh.',
        );

      case LoadStatus.success:
        return LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

            final availableWidth = constraints.maxWidth / textScale;

            final columns = availableWidth >= 800
                ? 4
                : availableWidth >= 500
                ? 3
                : availableWidth >= 300
                ? 2
                : 1;

            final cardWidth =
                (constraints.maxWidth - (columns - 1) * 12) / columns;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: viewModel.categories.map((category) {
                return SizedBox(
                  key: ValueKey(category.id),
                  width: cardWidth,
                  child: CategoryCard(
                    category: category,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CategoryRecipesView(categoryName: category.name),
                        ),
                      );
                    },
                  ),
                );
              }).toList(),
            );
          },
        );
    }
  }
}
