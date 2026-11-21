import 'package:flutter/material.dart';

import '../models/filter.dart';

class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key, required this.currentFilters});

  final Map<Filter, bool> currentFilters;

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  late bool _glutenFreeFilterSet;
  late bool _lactoseFreeFilterSet;
  late bool _vegetarianFilterSet;
  late bool _veganFilterSet;

  @override
  void initState() {
    super.initState();
    _glutenFreeFilterSet = widget.currentFilters[Filter.glutenFree] ?? false;
    _lactoseFreeFilterSet = widget.currentFilters[Filter.lactoseFree] ?? false;
    _vegetarianFilterSet = widget.currentFilters[Filter.vegetarian] ?? false;
    _veganFilterSet = widget.currentFilters[Filter.vegan] ?? false;
  }

  Widget _buildSwitch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    final theme = Theme.of(context);
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title, style: theme.textTheme.titleLarge),
      subtitle: Text(subtitle, style: theme.textTheme.bodyMedium),
      activeThumbColor: theme.colorScheme.tertiary,
      contentPadding: const EdgeInsets.only(left: 34, right: 22),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Map<Filter, bool>>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        Navigator.of(context).pop({
          Filter.glutenFree: _glutenFreeFilterSet,
          Filter.lactoseFree: _lactoseFreeFilterSet,
          Filter.vegetarian: _vegetarianFilterSet,
          Filter.vegan: _veganFilterSet,
        });
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Your Filters')),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              _buildSwitch(
                'Gluten-free',
                'Only include gluten-free meals.',
                _glutenFreeFilterSet,
                (isChecked) => setState(() => _glutenFreeFilterSet = isChecked),
              ),
              _buildSwitch(
                'Lactose-free',
                'Only include lactose-free meals.',
                _lactoseFreeFilterSet,
                (isChecked) =>
                    setState(() => _lactoseFreeFilterSet = isChecked),
              ),
              _buildSwitch(
                'Vegetarian',
                'Only include vegetarian meals.',
                _vegetarianFilterSet,
                (isChecked) => setState(() => _vegetarianFilterSet = isChecked),
              ),
              _buildSwitch(
                'Vegan',
                'Only include vegan meals.',
                _veganFilterSet,
                (isChecked) => setState(() => _veganFilterSet = isChecked),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
