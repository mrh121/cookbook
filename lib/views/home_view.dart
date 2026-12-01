import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/recipe_viewmodel.dart';
import '../widgets/recipe_card.dart';
import '../widgets/category_card.dart';
import '../widgets/state_widgets.dart';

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'What are we cooking today?',
                  style: theme.textTheme.headlineLarge,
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
                      child: Text(
                        'Featured Recipe',
                        style: theme.textTheme.titleLarge,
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
                const SizedBox(height: 12),

                _buildFeaturedRecipe(viewModel),

                const SizedBox(height: 32),

                Text('Browse Categories', style: theme.textTheme.titleLarge),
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
            return RecipeCard(
              recipe: recipe,
              heroTag: 'featured-${recipe.id}',
              imageAspectRatio: constraints.maxWidth >= 600 ? 3 / 1 : 4 / 3,
              onTap: () {
                // Recipe detail navigation will be added later.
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
            final columns = constraints.maxWidth >= 800
                ? 4
                : constraints.maxWidth >= 500
                ? 3
                : 2;

            final cardWidth =
                (constraints.maxWidth - (columns - 1) * 12) / columns;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: viewModel.categories.map((category) {
                return SizedBox(
                  width: cardWidth,
                  child: CategoryCard(
                    category: category,
                    onTap: () {
                      // Category navigation will be added later.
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
