import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../data/meal_preferences.dart';
import '../models/filter.dart';
import '../models/meal.dart';
import '../widgets/main_drawer.dart';
import 'categories.dart';
import 'filters.dart';
import 'meals.dart';

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key, required this.preferences});

  final MealPreferences preferences;

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int _selectedPageIndex = 0;
  late final ValueNotifier<List<Meal>> _favoriteMeals;
  late Map<Filter, bool> _selectedFilters;

  @override
  void initState() {
    super.initState();
    final favoriteIds = widget.preferences.favoriteIds;
    _favoriteMeals = ValueNotifier(
      dummyMeals.where((meal) => favoriteIds.contains(meal.id)).toList(),
    );
    _selectedFilters = widget.preferences.selectedFilters;
  }

  @override
  void dispose() {
    _favoriteMeals.dispose();
    super.dispose();
  }

  List<Meal> get _availableMeals {
    return dummyMeals.where((meal) {
      if (_selectedFilters[Filter.glutenFree] == true && !meal.isGlutenFree) {
        return false;
      }
      if (_selectedFilters[Filter.lactoseFree] == true && !meal.isLactoseFree) {
        return false;
      }
      if (_selectedFilters[Filter.vegetarian] == true && !meal.isVegetarian) {
        return false;
      }
      if (_selectedFilters[Filter.vegan] == true && !meal.isVegan) {
        return false;
      }
      return true;
    }).toList();
  }

  void _selectPage(int index) {
    if (index == _selectedPageIndex) return;
    setState(() => _selectedPageIndex = index);
  }

  void _showInfoMessage(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
      );
  }

  void _toggleMealFavoriteStatus(Meal meal) {
    final updatedMeals = [..._favoriteMeals.value];
    final isExisting = updatedMeals.contains(meal);

    setState(() {
      if (isExisting) {
        updatedMeals.remove(meal);
      } else {
        updatedMeals.add(meal);
      }
      _favoriteMeals.value = List<Meal>.unmodifiable(updatedMeals);
    });

    _showInfoMessage(
      isExisting ? 'Meal removed from favorites.' : 'Meal added to favorites!',
    );
    unawaited(_savePreferences(widget.preferences.saveFavorites(updatedMeals)));
  }

  Future<void> _setScreen(String identifier) async {
    final navigator = Navigator.of(context);
    navigator.pop();

    if (identifier == 'meals') {
      _selectPage(0);
      return;
    }

    final result = await navigator.push<Map<Filter, bool>>(
      MaterialPageRoute(
        builder: (context) => FiltersScreen(currentFilters: _selectedFilters),
      ),
    );
    if (!mounted || result == null || mapEquals(_selectedFilters, result)) {
      return;
    }

    setState(() => _selectedFilters = result);
    await _savePreferences(widget.preferences.saveFilters(result));
  }

  Future<void> _savePreferences(Future<void> save) async {
    try {
      await save;
    } catch (error) {
      debugPrint('Could not save Meals App preferences: $error');
      if (mounted) {
        _showInfoMessage('Could not save your changes for next time.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget activePage = CategoriesScreen(
      onToggleFavorite: _toggleMealFavoriteStatus,
      availableMeals: _availableMeals,
      favoriteMeals: _favoriteMeals,
    );
    String activePageTitle = 'Categories';

    if (_selectedPageIndex == 1) {
      activePage = MealsScreen(
        meals: _favoriteMeals.value,
        favoriteMeals: _favoriteMeals,
        onToggleFavorite: _toggleMealFavoriteStatus,
      );
      activePageTitle = 'Your Favorites';
    }

    return Scaffold(
      appBar: AppBar(title: Text(activePageTitle)),
      body: SafeArea(top: false, bottom: false, child: activePage),
      drawer: MainDrawer(onSelectScreen: _setScreen),
      bottomNavigationBar: BottomNavigationBar(
        onTap: _selectPage,
        currentIndex: _selectedPageIndex,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.set_meal),
            label: 'Categories',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Favorites'),
        ],
      ),
    );
  }
}
