import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/image_comparison.dart';
import '../models/satellite_location.dart';
import '../providers/satellite_provider.dart';
import '../widgets/page_layout.dart';
import 'comparison_screen.dart';
import 'images_screen.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  SatelliteLocation _location = satelliteLocations.first;
  SatellitePeriod _period = SatellitePeriod.oneYear;

  void _search() {
    final location = _location;
    final period = _period;
    unawaited(context.read<SatelliteProvider>().search(location, period));
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ImagesScreen(location: location, period: period),
      ),
    );
  }

  void _openComparison(ImageComparison comparison) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ComparisonScreen(comparison: comparison),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              const _Header(),
              const SizedBox(height: 24),
              Text('Vyber lokalitu', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 10.0;
                  final columns = switch (constraints.maxWidth) {
                    >= 760 => 4,
                    >= 300 => 2,
                    _ => 1,
                  };
                  final width =
                      (constraints.maxWidth - gap * (columns - 1)) / columns;
                  return Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      for (final location in satelliteLocations)
                        SizedBox(
                          width: width,
                          child: _LocationTile(
                            location: location,
                            selected: location == _location,
                            onTap: () => setState(() => _location = location),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<SatellitePeriod>(
                initialValue: _period,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Obdobie'),
                items: [
                  for (final period in SatellitePeriod.values)
                    DropdownMenuItem(value: period, child: Text(period.label)),
                ],
                onChanged: (period) {
                  if (period != null) setState(() => _period = period);
                },
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _search,
                icon: const Icon(Icons.search_rounded),
                label: const Text('Vyhľadať snímky'),
              ),
              const SizedBox(height: 30),
              Text('Uložené porovnania', style: theme.textTheme.titleLarge),
              const SizedBox(height: 10),
              _SavedComparisons(onOpen: _openComparison),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF203D36), Color(0xFF162831)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Earth Rewind',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Porovnaj satelitné snímky rovnakého miesta v čase.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Icon(
            Icons.public_rounded,
            size: 44,
            color: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}

class _LocationTile extends StatelessWidget {
  const _LocationTile({
    required this.location,
    required this.selected,
    required this.onTap,
  });

  final SatelliteLocation location;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.location_on_rounded
                      : Icons.location_on_outlined,
                  size: 22,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(location.name, style: theme.textTheme.titleSmall),
                      Text(
                        location.region,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedComparisons extends StatelessWidget {
  const _SavedComparisons({required this.onOpen});

  final ValueChanged<ImageComparison> onOpen;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SatelliteProvider>();
    final colors = Theme.of(context).colorScheme;
    if (provider.isRestoring) return const LinearProgressIndicator();
    if (provider.restoreFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Uložené porovnania sa nepodarilo načítať.'),
          TextButton(
            onPressed: provider.restoreSaved,
            child: const Text('Načítať znova'),
          ),
        ],
      );
    }
    if (provider.saved.isEmpty) {
      return Text(
        'Zatiaľ nemáš uložené porovnania.',
        style: TextStyle(color: colors.onSurfaceVariant),
      );
    }
    return Column(
      children: [
        for (final comparison in provider.saved)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: colors.surfaceContainerLow,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(Icons.bookmark_rounded, color: colors.primary),
              title: Text(comparison.location.name),
              subtitle: Text(comparison.dateLabel),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => onOpen(comparison),
            ),
          ),
      ],
    );
  }
}
