import 'package:geocoding/geocoding.dart';

Future<String> resolveAddress(double latitude, double longitude) async {
  final fallback =
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';

  try {
    final results = await Geocoding()
        .placemarkFromCoordinates(latitude, longitude)
        .timeout(const Duration(seconds: 5));
    if (results.isEmpty) return fallback;

    final place = results.first;
    final parts =
        [place.street, place.locality, place.postalCode, place.country]
            .whereType<String>()
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty)
            .toSet();

    return parts.isEmpty ? fallback : parts.join(', ');
  } catch (_) {
    return fallback;
  }
}
