import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/image_comparison.dart';
import '../models/satellite_image.dart';
import '../providers/satellite_provider.dart';
import '../widgets/page_layout.dart';

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key, required this.comparison});

  final ImageComparison comparison;

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  late Future<Uint8List> _earlierImage;
  late Future<Uint8List> _laterImage;

  @override
  void initState() {
    super.initState();
    _earlierImage = _load(widget.comparison.earlier);
    _laterImage = _load(widget.comparison.later);
  }

  Future<Uint8List> _load(SatelliteImage image) => context
      .read<SatelliteProvider>()
      .loadImage(widget.comparison.location, image);

  Future<void> _toggleSaved() async {
    final provider = context.read<SatelliteProvider>();
    final wasSaved = provider.isSaved(widget.comparison);
    final success = await provider.toggleSaved(widget.comparison);
    if (!mounted) return;

    final message = switch ((success, wasSaved)) {
      (true, false) => 'Porovnanie je uložené.',
      (true, true) => 'Porovnanie je odstránené z uložených.',
      _ => 'Zmenu sa nepodarilo uložiť. Skús znova.',
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final comparison = widget.comparison;
    final provider = context.watch<SatelliteProvider>();
    final saved = provider.isSaved(comparison);
    final theme = Theme.of(context);
    final firstYear = comparison.earlier.day.year;
    final secondYear = comparison.later.day.year;
    final years = firstYear == secondYear
        ? '$firstYear'
        : '$firstYear, $secondYear';

    final earlierPanel = _ImagePanel(
      label: 'Staršia snímka',
      image: comparison.earlier,
      bytes: _earlierImage,
      onRetry: () => setState(() => _earlierImage = _load(comparison.earlier)),
    );
    final laterPanel = _ImagePanel(
      label: 'Novšia snímka',
      image: comparison.later,
      bytes: _laterImage,
      onRetry: () => setState(() => _laterImage = _load(comparison.later)),
    );

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Porovnanie snímok'),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: PageWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                comparison.location.name,
                style: theme.textTheme.headlineMedium,
              ),
              Text(
                comparison.location.region,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 660) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: earlierPanel),
                        const SizedBox(width: 16),
                        Expanded(child: laterPanel),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      earlierPanel,
                      const SizedBox(height: 16),
                      laterPanel,
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Contains modified Copernicus Sentinel data $years. '
                'Microsoft Planetary Computer.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (provider.restoreFailed) ...[
                const SizedBox(height: 12),
                const Text(
                  'Na úvodnej obrazovke načítaj uložené porovnania znova.',
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: PageAction(
        child: FilledButton.icon(
          onPressed: provider.canSave ? _toggleSaved : null,
          icon: Icon(
            saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          ),
          label: Text(
            provider.isSaving
                ? 'Ukladám…'
                : saved
                ? 'Odstrániť z uložených'
                : 'Uložiť porovnanie',
          ),
        ),
      ),
    );
  }
}

class _ImagePanel extends StatelessWidget {
  const _ImagePanel({
    required this.label,
    required this.image,
    required this.bytes,
    required this.onRetry,
  });

  final String label;
  final SatelliteImage image;
  final Future<Uint8List> bytes;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: colors.primary)),
                Text(image.dateLabel, style: theme.textTheme.titleLarge),
                Text(image.cloudLabel, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ColoredBox(
              color: colors.surfaceContainer,
              child: FutureBuilder<Uint8List>(
                future: bytes,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(
                      child: CircularProgressIndicator.adaptive(),
                    );
                  }
                  final data = snapshot.data;
                  if (data == null) return _imageError();
                  return Image.memory(
                    data,
                    fit: BoxFit.contain,
                    semanticLabel: '$label, ${image.dateLabel}',
                    errorBuilder: (_, _, _) => _imageError(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageError() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.broken_image_outlined),
            const SizedBox(height: 8),
            const Text(
              'Snímku sa nepodarilo načítať.',
              textAlign: TextAlign.center,
            ),
            TextButton(onPressed: onRetry, child: const Text('Skúsiť znova')),
          ],
        ),
      ),
    );
  }
}
