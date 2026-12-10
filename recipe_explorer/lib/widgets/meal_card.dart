import 'package:flutter/material.dart';
import '../models/meal.dart';

// Simple reusable widget to display a meal in a list
// Used by MealListScreen, SearchScreen, and FavoritesScreen
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            meal.thumbnail,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            // Handle broken images gracefully
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 60,
                height: 60,
                color: theme.colorScheme.surfaceContainerHighest,
                child: Icon(Icons.restaurant, size: 30, color: theme.colorScheme.onSurfaceVariant),
              );
            },
          ),
        ),
        title: Text(
          meal.name,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: (meal.category.isNotEmpty || meal.area.isNotEmpty)
            ? Text(
                [meal.category, meal.area].where((s) => s.isNotEmpty).join(' • '),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}