import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../viewmodels/cookbook_viewmodel.dart';
import '../viewmodels/recipe_viewmodel.dart';
import 'recipe_card.dart';

class SwipeableRecipeCard extends StatefulWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final String heroTag;
  final double imageAspectRatio;

  const SwipeableRecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    required this.heroTag,
    this.imageAspectRatio = 4 / 3,
  });

  @override
  State<SwipeableRecipeCard> createState() => _SwipeableRecipeCardState();
}

class _SwipeableRecipeCardState extends State<SwipeableRecipeCard> {
  bool _isUpdating = false;

  Future<void> _updateRecipe({required bool remove}) async {
    if (_isUpdating) return;

    final cookbook = context.read<CookbookViewModel>();
    final service = context.read<RecipeService>();
    final messenger = ScaffoldMessenger.of(context);
    final recipe = widget.recipe;

    setState(() {
      _isUpdating = true;
    });

    bool success = false;

    try {
      success = remove
          ? await cookbook.removeRecipe(recipe.id)
          : await cookbook.saveCompleteRecipe(recipe, service);
    } catch (_) {
      success = false;
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }

    if (!messenger.mounted) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? remove
                      ? '${recipe.name} removed from cookbook.'
                      : '${recipe.name} saved to cookbook!'
                : 'Unable to update cookbook. Try again.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cookbook = context.watch<CookbookViewModel>();
    final theme = Theme.of(context);

    final isSaved = cookbook.isSaved(widget.recipe.id);

    final canEdit =
        !_isUpdating &&
        !cookbook.state.isSaving &&
        (cookbook.state.status == LoadStatus.success ||
            cookbook.state.status == LoadStatus.empty);

    return Dismissible(
      key: ValueKey(widget.heroTag),

      direction: !canEdit
          ? DismissDirection.none
          : isSaved
          ? DismissDirection.endToStart
          : DismissDirection.startToEnd,

      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.3,
      },

      background: Container(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_add,
              color: theme.colorScheme.onPrimary,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text('Save', style: TextStyle(color: theme.colorScheme.onPrimary)),
          ],
        ),
      ),

      secondaryBackground: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_remove,
              color: theme.colorScheme.onError,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text('Remove', style: TextStyle(color: theme.colorScheme.onError)),
          ],
        ),
      ),

      confirmDismiss: (direction) async {
        await _updateRecipe(remove: direction == DismissDirection.endToStart);

        return false;
      },

      child: Stack(
        children: [
          RecipeCard(
            recipe: widget.recipe,
            heroTag: widget.heroTag,
            imageAspectRatio: widget.imageAspectRatio,
            isSaved: isSaved,
            onTap: widget.onTap,
            onFavorite: canEdit ? () => _updateRecipe(remove: isSaved) : null,
          ),

          if (_isUpdating)
            Positioned(
              top: 12,
              right: 12,
              child: Material(
                color: theme.colorScheme.surface,
                shape: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      semanticsLabel: 'Updating cookbook',
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
