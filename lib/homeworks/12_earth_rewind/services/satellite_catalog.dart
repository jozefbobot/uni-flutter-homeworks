import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../models/satellite_image.dart';
import '../models/satellite_location.dart';

class SatelliteCatalogException implements Exception {
  const SatelliteCatalogException(this.message);

  final String message;
}

class SatelliteCatalog {
  SatelliteCatalog({http.Client? client}) : _client = client ?? http.Client();

  static const _host = 'planetarycomputer.microsoft.com';
  static const _collection = 'sentinel-2-l2a';
  static const _timeout = Duration(seconds: 25);

  final http.Client _client;

  Future<List<SatelliteImage>> search(
    SatelliteLocation location,
    SatellitePeriod period,
  ) async {
    final now = DateTime.now().toUtc();
    final start = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: period.days - 1));
    final uri = Uri.https(_host, '/api/stac/v1/search', {
      'collections': _collection,
      'bbox': location.bbox,
      'datetime': '${start.toIso8601String()}/${now.toIso8601String()}',
      'limit': '60',
      'sortby': 'properties.eo:cloud_cover,-properties.datetime',
      'fields': '-assets,-links',
    });

    final response = await _get(uri);
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is! Map<String, dynamic> || json['features'] is! List) {
        throw const FormatException('Očakávala sa kolekcia snímok.');
      }

      final imagesByDay = <DateTime, SatelliteImage>{};
      for (final feature in json['features'] as List) {
        if (feature is! Map<String, dynamic> ||
            feature['properties'] is! Map<String, dynamic> ||
            !_coversLocation(feature['geometry'], location)) {
          continue;
        }

        final properties = feature['properties'] as Map<String, dynamic>;
        final image = SatelliteImage.fromJson({
          'id': feature['id'],
          'capturedAt': properties['datetime'],
          'cloudCover': properties['eo:cloud_cover'],
        });
        final existing = imagesByDay[image.day];
        if (existing == null ||
            (image.cloudCover ?? 101) < (existing.cloudCover ?? 101)) {
          imagesByDay[image.day] = image;
        }
      }

      final images = imagesByDay.values.toList()
        ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
      return List.unmodifiable(images);
    } on FormatException {
      throw const SatelliteCatalogException(
        'Odpoveď satelitného katalógu sa nepodarilo prečítať.',
      );
    }
  }

  Future<Uint8List> loadImage(
    SatelliteLocation location,
    SatelliteImage image,
  ) async {
    // Both dates use identical bounds, output projection and dimensions.
    final uri = Uri.https(
      _host,
      '/api/data/v1/item/bbox/${location.bbox}/768x576.jpg',
      {
        'collection': _collection,
        'item': image.id,
        'assets': 'visual',
        'asset_bidx': 'visual|1,2,3',
        'coord_crs': 'EPSG:4326',
        'dst_crs': 'EPSG:4326',
      },
    );
    final response = await _get(uri);
    return response.bodyBytes;
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw SatelliteCatalogException(
          'Satelitná služba vrátila chybu (${response.statusCode}).',
        );
      }
      return response;
    } on TimeoutException {
      throw const SatelliteCatalogException('Satelitná služba neodpovedá.');
    } on http.ClientException {
      throw const SatelliteCatalogException(
        'Nepodarilo sa pripojiť k satelitnej službe. Skontroluj pripojenie.',
      );
    }
  }

  bool _coversLocation(Object? geometry, SatelliteLocation location) {
    if (geometry is! Map<String, dynamic>) return false;
    final coordinates = geometry['coordinates'];
    if (coordinates is! List) return false;

    // Intersecting scenes can cover only part of the selected crop.
    return switch (geometry['type']) {
      'Polygon' => _polygonCoversLocation(coordinates, location),
      'MultiPolygon' => coordinates.any(
        (polygon) =>
            polygon is List && _polygonCoversLocation(polygon, location),
      ),
      _ => false,
    };
  }

  bool _polygonCoversLocation(List polygon, SatelliteLocation location) {
    if (polygon.isEmpty || polygon.first is! List) return false;
    final ring = <(double, double)>[];
    for (final point in polygon.first as List) {
      if (point case [num longitude, num latitude, ...]) {
        ring.add((longitude.toDouble(), latitude.toDouble()));
      } else {
        return false;
      }
    }
    if (ring.length < 4) return false;

    final corners = [
      (location.west, location.south),
      (location.west, location.north),
      (location.east, location.south),
      (location.east, location.north),
    ];
    return corners.every((corner) => _containsPoint(ring, corner));
  }

  bool _containsPoint(List<(double, double)> ring, (double, double) point) {
    final (longitude, latitude) = point;
    var inside = false;
    var (previousX, previousY) = ring.last;
    for (final (x, y) in ring) {
      if ((y > latitude) != (previousY > latitude)) {
        final crossing = x + (previousX - x) * (latitude - y) / (previousY - y);
        if (longitude < crossing) inside = !inside;
      }
      previousX = x;
      previousY = y;
    }
    return inside;
  }

  void close() => _client.close();
}
