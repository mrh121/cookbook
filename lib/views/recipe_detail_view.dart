import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../viewmodels/recipe_viewmodel.dart';
import '../viewmodels/recipe_detail_viewmodel.dart';
import '../viewmodels/cookbook_viewmodel.dart';
import '../widgets/state_widgets.dart';

class RecipeDetailView extends StatelessWidget {
  final Recipe recipe;
  final String heroTag;

  const RecipeDetailView({
    super.key,
    required this.recipe,
    required this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) =>
          RecipeDetailViewModel(context.read<RecipeService>(), recipe)
            ..loadRecipe(),
      child: _RecipeDetailContent(initialRecipe: recipe, heroTag: heroTag),
    );
  }
}

class _RecipeDetailContent extends StatelessWidget {
  final Recipe initialRecipe;
  final String heroTag;

  const _RecipeDetailContent({
    required this.initialRecipe,
    required this.heroTag,
  });

  Future<void> _toggleSave(BuildContext context, Recipe recipe) async {
    final cookbook = context.read<CookbookViewModel>();
    final wasSaved = cookbook.isSaved(recipe.id);

    final success = await cookbook.toggleRecipe(recipe);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? wasSaved
                      ? 'Recipe removed from cookbook.'
                      : 'Recipe saved to cookbook!'
                : 'Unable to update cookbook.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipeDetailViewModel>();

    final cookbook = context.watch<CookbookViewModel>();

    final state = viewModel.state;
    final recipe = state.recipe ?? initialRecipe;
    final isSaved = cookbook.isSaved(recipe.id);
    final theme = Theme.of(context);

    final canSave =
        state.status == LoadStatus.success &&
        !cookbook.state.isSaving &&
        (cookbook.state.status == LoadStatus.success ||
            cookbook.state.status == LoadStatus.empty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove from cookbook' : 'Save to cookbook',
            onPressed: canSave ? () => _toggleSave(context, recipe) : null,
            icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: heroTag,
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        initialRecipe.imageUrl,
                        fit: BoxFit.cover,
                        semanticLabel: 'Photo of ${recipe.name}',
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: theme.colorScheme.primaryContainer,
                            child: const Icon(Icons.restaurant, size: 64),
                          );
                        },
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(recipe.name, style: theme.textTheme.headlineLarge),
                        const SizedBox(height: 12),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (recipe.category.isNotEmpty)
                              Chip(
                                avatar: const Icon(
                                  Icons.restaurant_menu,
                                  size: 18,
                                ),
                                label: Text(recipe.category),
                              ),
                            if (recipe.area.isNotEmpty)
                              Chip(
                                avatar: const Icon(Icons.public, size: 18),
                                label: Text(recipe.area),
                              ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        _buildDetails(
                          context,
                          viewModel,
                          recipe,
                          isSaved,
                          canSave,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    RecipeDetailViewModel viewModel,
    Recipe recipe,
    bool isSaved,
    bool canSave,
  ) {
    final theme = Theme.of(context);

    switch (viewModel.state.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const LoadingState(message: 'Loading recipe details...');

      case LoadStatus.error:
        return ErrorState(
          message: viewModel.state.errorMessage ?? 'Unable to load recipe.',
          onRetry: viewModel.loadRecipe,
        );

      case LoadStatus.empty:
        return const EmptyState(
          icon: Icons.restaurant_menu,
          title: 'Recipe unavailable',
          message: 'This recipe could not be found.',
        );

      case LoadStatus.success:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: canSave ? () => _toggleSave(context, recipe) : null,
                icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                label: Text(
                  isSaved ? 'Remove from Cookbook' : 'Save to Cookbook',
                ),
              ),
            ),

            const SizedBox(height: 32),

            Text('Ingredients', style: theme.textTheme.titleLarge),

            const SizedBox(height: 12),

            if (recipe.ingredients.isEmpty)
              const Text('No ingredients available.'),

            ...recipe.ingredients.map(
              (ingredient) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        ingredient.name,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        ingredient.measure,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 24),

            Text('Cooking Instructions', style: theme.textTheme.titleLarge),

            const SizedBox(height: 16),

            Text(
              recipe.instructions.isEmpty
                  ? 'No instructions available.'
                  : recipe.instructions,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
            ),

            const SizedBox(height: 32),
          ],
        );
    }
  }
}
