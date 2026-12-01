import 'package:flutter/material.dart';

import '../models/recipe.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final bool isSaved;
  final String? heroTag;
  final double imageAspectRatio;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.onFavorite,
    this.isSaved = false,
    this.heroTag,
    this.imageAspectRatio = 4 / 3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final image = Image.network(
      recipe.imageUrl,
      width: double.infinity,
      fit: BoxFit.cover,
      semanticLabel: 'Photo of ${recipe.name}',
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.restaurant,
            size: 48,
            color: theme.colorScheme.primary,
          ),
        );
      },
    );

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: imageAspectRatio,
                  child: heroTag == null
                      ? image
                      : Hero(tag: heroTag!, child: image),
                ),
                if (onFavorite != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: theme.colorScheme.surface,
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: isSaved
                            ? 'Remove from cookbook'
                            : 'Save to cookbook',
                        onPressed: onFavorite,
                        icon: Icon(
                          isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (recipe.category.isNotEmpty || recipe.area.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      [
                        recipe.category,
                        recipe.area,
                      ].where((value) => value.isNotEmpty).join(' • '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
