import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../widgets/meal_item.dart';
import 'meal_details.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({
    super.key,
    this.title,
    required this.meals,
    required this.favoriteMeals,
    required this.onToggleFavorite,
  });

  final String? title;
  final List<Meal> meals;
  final ValueListenable<List<Meal>> favoriteMeals;
  final void Function(Meal meal) onToggleFavorite;

  void _selectMeal(BuildContext context, Meal meal) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => MealDetailsScreen(
          meal: meal,
          favoriteMeals: favoriteMeals,
          onToggleFavorite: onToggleFavorite,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenTitle = title;
    Widget content = ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: meals.length,
      itemBuilder: (ctx, index) => MealItem(
        meal: meals[index],
        onSelectMeal: (meal) => _selectMeal(ctx, meal),
      ),
    );

    if (meals.isEmpty) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Uh oh... nothing here!',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              Text(
                screenTitle == null
                    ? 'Tap the star on a recipe to save it here.'
                    : 'Try selecting a different category or changing filters!',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }

    if (screenTitle == null) return content;
    return Scaffold(
      appBar: AppBar(title: Text(screenTitle)),
      body: SafeArea(top: false, child: content),
    );
  }
}
