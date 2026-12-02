import 'package:flutter/foundation.dart';

import '../models/image_comparison.dart';
import '../models/satellite_image.dart';
import '../models/satellite_location.dart';
import '../services/satellite_catalog.dart';
import '../services/saved_comparisons_store.dart';

class SatelliteProvider extends ChangeNotifier {
  SatelliteProvider({SatelliteCatalog? catalog, SavedComparisonsStore? store})
    : _catalog = catalog ?? SatelliteCatalog(),
      _store = store ?? SavedComparisonsStore();

  final SatelliteCatalog _catalog;
  final SavedComparisonsStore _store;

  List<SatelliteImage> _images = const [];
  final List<SatelliteImage> _selected = [];
  List<ImageComparison> _saved = const [];
  bool _isSearching = false;
  bool _isRestoring = false;
  bool _isSaving = false;
  bool _restoreFailed = false;
  bool _disposed = false;
  int _searchId = 0;
  String? _searchError;

  List<SatelliteImage> get images => _images;
  int get selectedCount => _selected.length;
  List<ImageComparison> get saved => _saved;
  bool get isSearching => _isSearching;
  bool get isRestoring => _isRestoring;
  bool get isSaving => _isSaving;
  bool get restoreFailed => _restoreFailed;
  bool get canSave => !_isRestoring && !_isSaving && !_restoreFailed;
  String? get searchError => _searchError;

  Future<void> search(
    SatelliteLocation location,
    SatellitePeriod period,
  ) async {
    final searchId = ++_searchId;
    _images = const [];
    _selected.clear();
    _isSearching = true;
    _searchError = null;
    _notify();

    try {
      final images = await _catalog.search(location, period);
      if (searchId == _searchId) _images = images;
    } on SatelliteCatalogException catch (error) {
      if (searchId == _searchId) _searchError = error.message;
    } finally {
      if (searchId == _searchId) {
        _isSearching = false;
        _notify();
      }
    }
  }

  bool isSelected(SatelliteImage image) => _selected.contains(image);

  void toggleSelection(SatelliteImage image) {
    if (_selected.remove(image)) {
      _notify();
    } else if (_selected.length < 2) {
      _selected.add(image);
      _notify();
    }
  }

  void clearSelection() {
    _selected.clear();
    _notify();
  }

  ImageComparison? comparisonFor(SatelliteLocation location) {
    if (_selected.length != 2) return null;
    final ordered = [..._selected]
      ..sort((a, b) => a.capturedAt.compareTo(b.capturedAt));
    return ImageComparison(
      location: location,
      earlier: ordered.first,
      later: ordered.last,
    );
  }

  Future<Uint8List> loadImage(
    SatelliteLocation location,
    SatelliteImage image,
  ) => _catalog.loadImage(location, image);

  Future<void> restoreSaved() async {
    if (_isRestoring || _isSaving) return;
    _isRestoring = true;
    _restoreFailed = false;
    _notify();

    try {
      _saved = await _store.load();
    } on Exception {
      _restoreFailed = true;
    } finally {
      _isRestoring = false;
      _notify();
    }
  }

  bool isSaved(ImageComparison comparison) =>
      _saved.any((item) => item.id == comparison.id);

  Future<bool> toggleSaved(ImageComparison comparison) async {
    if (!canSave) return false;
    final updated = isSaved(comparison)
        ? _saved.where((item) => item.id != comparison.id).toList()
        : [comparison, ..._saved];

    _isSaving = true;
    _notify();
    try {
      await _store.save(updated);
      _saved = List.unmodifiable(updated);
      return true;
    } on Exception {
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _searchId++;
    _catalog.close();
    super.dispose();
  }
}
