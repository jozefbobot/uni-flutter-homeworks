import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/meal.dart';

class MealDetailsScreen extends StatelessWidget {
  const MealDetailsScreen({
    super.key,
    required this.meal,
    required this.favoriteMeals,
    required this.onToggleFavorite,
  });

  final Meal meal;
  final ValueListenable<List<Meal>> favoriteMeals;
  final void Function(Meal meal) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sectionStyle = theme.textTheme.titleLarge?.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.bold,
    );
    final bodyStyle = theme.textTheme.bodyLarge;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Text(meal.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        actions: [
          ValueListenableBuilder<List<Meal>>(
            valueListenable: favoriteMeals,
            builder: (context, meals, child) {
              final isFavorite = meals.contains(meal);
              return IconButton(
                tooltip: isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
                onPressed: () => onToggleFavorite(meal),
                icon: Icon(isFavorite ? Icons.star : Icons.star_border),
                color: colors.primary,
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                meal.imageAsset,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ingredients', style: sectionStyle),
                    const SizedBox(height: 12),
                    ...meal.ingredients.map(
                      (ingredient) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('•', style: bodyStyle),
                            const SizedBox(width: 12),
                            Expanded(child: Text(ingredient, style: bodyStyle)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Steps', style: sectionStyle),
                    const SizedBox(height: 12),
                    for (final (index, step) in meal.steps.indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${index + 1}.', style: bodyStyle),
                            const SizedBox(width: 12),
                            Expanded(child: Text(step, style: bodyStyle)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
