import 'package:shared_preferences/shared_preferences.dart';

import '../models/filter.dart';
import '../models/meal.dart';

class MealPreferences {
  MealPreferences._(this._preferences);

  static const _favoriteIdsKey = 'meals.favoriteIds';
  static const _activeFiltersKey = 'meals.activeFilters';

  final SharedPreferencesWithCache _preferences;
  Future<void> _pendingWrite = Future<void>.value();

  static Future<MealPreferences> open() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {_favoriteIdsKey, _activeFiltersKey},
      ),
    );
    return MealPreferences._(preferences);
  }

  Set<String> get favoriteIds =>
      _preferences.getStringList(_favoriteIdsKey)?.toSet() ?? {};

  Map<Filter, bool> get selectedFilters {
    final active = _preferences.getStringList(_activeFiltersKey);
    if (active == null) return kInitialFilters;
    return {
      for (final filter in Filter.values) filter: active.contains(filter.name),
    };
  }

  Future<void> saveFavorites(List<Meal> meals) =>
      _writeList(_favoriteIdsKey, [for (final meal in meals) meal.id]);

  Future<void> saveFilters(Map<Filter, bool> filters) =>
      _writeList(_activeFiltersKey, [
        for (final filter in Filter.values)
          if (filters[filter] == true) filter.name,
      ]);

  Future<void> _writeList(String key, List<String> value) {
    final write = _pendingWrite.then(
      (_) => _preferences.setStringList(key, value),
    );
    // A failed write must not prevent a later change from being saved.
    _pendingWrite = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }
}
