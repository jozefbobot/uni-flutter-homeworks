import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/satellite_location.dart';
import '../providers/satellite_provider.dart';
import '../widgets/page_layout.dart';
import 'comparison_screen.dart';

class ImagesScreen extends StatelessWidget {
  const ImagesScreen({super.key, required this.location, required this.period});

  final SatelliteLocation location;
  final SatellitePeriod period;

  void _compare(BuildContext context) {
    final comparison = context.read<SatelliteProvider>().comparisonFor(
      location,
    );
    if (comparison == null) return;
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ComparisonScreen(comparison: comparison),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SatelliteProvider>();
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Dostupné snímky'),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: PageWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(location.name, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(period.label, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                Expanded(child: _imagesList(context, provider)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: PageAction(
        child: FilledButton.icon(
          onPressed: provider.selectedCount == 2
              ? () => _compare(context)
              : null,
          icon: const Icon(Icons.compare_outlined),
          label: const Text('Porovnať snímky'),
        ),
      ),
    );
  }

  Widget _imagesList(BuildContext context, SatelliteProvider provider) {
    if (provider.isSearching) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator.adaptive(),
            SizedBox(height: 14),
            Text('Načítavam satelitný katalóg…'),
          ],
        ),
      );
    }

    final error = provider.searchError;
    if (error != null) {
      return _SearchMessage(
        icon: Icons.cloud_off_outlined,
        message: error,
        action: 'Skúsiť znova',
        onPressed: () => provider.search(location, period),
      );
    }
    if (provider.images.length < 2) {
      return _SearchMessage(
        icon: Icons.image_search_outlined,
        message: 'Pre toto obdobie sa nenašli dva dostupné dátumy.',
        action: 'Zmeniť obdobie alebo lokalitu',
        onPressed: () => Navigator.pop(context),
      );
    }

    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Vyber dve snímky z rôznych dátumov.'),
        Row(
          children: [
            Expanded(child: Text('Vybrané ${provider.selectedCount}/2')),
            TextButton(
              onPressed: provider.selectedCount == 0
                  ? null
                  : provider.clearSelection,
              child: const Text('Zrušiť výber'),
            ),
          ],
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 12),
            itemCount: provider.images.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final image = provider.images[index];
              final selected = provider.isSelected(image);
              return Material(
                color: selected
                    ? colors.primaryContainer
                    : colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  title: Text(image.dateLabel),
                  subtitle: Text(image.cloudLabel),
                  secondary: const Icon(Icons.satellite_alt_outlined),
                  value: selected,
                  selected: selected,
                  onChanged: selected || provider.selectedCount < 2
                      ? (_) => provider.toggleSelection(image)
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchMessage extends StatelessWidget {
  const _SearchMessage({
    required this.icon,
    required this.message,
    required this.action,
    required this.onPressed,
  });

  final IconData icon;
  final String message;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 38),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            TextButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
