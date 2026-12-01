import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/recipe_viewmodel.dart';
import '../widgets/swipeable_recipe_card.dart';
import '../widgets/state_widgets.dart';
import 'recipe_detail_view.dart';

enum SearchMode { name, ingredient }

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _searchController = TextEditingController();

  SearchMode _searchMode = SearchMode.name;

  void _search() {
    FocusScope.of(context).unfocus();

    final viewModel = context.read<RecipeViewModel>();
    final query = _searchController.text.trim();

    if (_searchMode == SearchMode.name) {
      viewModel.searchRecipes(query);
    } else {
      viewModel.searchByIngredient(query);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<RecipeViewModel>().clearResults();
    setState(() {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<RecipeViewModel>();
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Find your next meal',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Search for a recipe or use an ingredient '
                'you already have.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: _searchMode == SearchMode.name
                      ? 'Recipe name'
                      : 'Ingredient',
                  hintText: _searchMode == SearchMode.name
                      ? 'Search recipes...'
                      : 'Search ingredients...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 16),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Recipe Name'),
                    selected: _searchMode == SearchMode.name,
                    onSelected: (_) {
                      setState(() {
                        _searchMode = SearchMode.name;
                      });
                      context.read<RecipeViewModel>().clearResults();
                    },
                  ),
                  ChoiceChip(
                    label: const Text('Ingredient'),
                    selected: _searchMode == SearchMode.ingredient,
                    onSelected: (_) {
                      setState(() {
                        _searchMode = SearchMode.ingredient;
                      });
                      context.read<RecipeViewModel>().clearResults();
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _searchController.text.trim().isEmpty
                      ? null
                      : _search,
                  icon: const Icon(Icons.search),
                  label: const Text('Search'),
                ),
              ),

              const SizedBox(height: 24),

              _buildResults(viewModel),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(RecipeViewModel viewModel) {
    final state = viewModel.state;

    switch (state.status) {
      case LoadStatus.initial:
        return const EmptyState(
          icon: Icons.search,
          title: 'Discover something delicious',
          message: 'Enter a recipe name or ingredient to get started.',
        );

      case LoadStatus.loading:
        return const LoadingState(message: 'Searching for recipes...');

      case LoadStatus.error:
        return ErrorState(
          message: state.errorMessage ?? 'Unable to search recipes.',
          onRetry: _search,
        );

      case LoadStatus.empty:
        return const EmptyState(
          icon: Icons.search_off,
          title: 'No recipes found',
          message: 'Try a different recipe name or ingredient.',
        );

      case LoadStatus.success:
        return LayoutBuilder(
          builder: (context, constraints) {
            final theme = Theme.of(context);

            final columns = constraints.maxWidth >= 800
                ? 3
                : constraints.maxWidth >= 500
                ? 2
                : 1;

            final cardWidth =
                (constraints.maxWidth - (columns - 1) * 12) / columns;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${state.recipes.length} '
                  '${state.recipes.length == 1 ? 'recipe' : 'recipes'} found',
                  style: theme.textTheme.titleMedium,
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
                    return SizedBox(
                      key: ValueKey(recipe.id),
                      width: cardWidth,
                      child: SwipeableRecipeCard(
                        recipe: recipe,
                        heroTag: 'search-${recipe.id}',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailView(
                                recipe: recipe,
                                heroTag: 'search-${recipe.id}',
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
