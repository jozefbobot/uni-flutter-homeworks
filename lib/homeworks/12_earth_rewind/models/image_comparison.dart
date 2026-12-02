import 'satellite_image.dart';
import 'satellite_location.dart';

class ImageComparison {
  const ImageComparison({
    required this.location,
    required this.earlier,
    required this.later,
  });

  final SatelliteLocation location;
  final SatelliteImage earlier;
  final SatelliteImage later;

  String get id => '${location.bbox}/${earlier.id}/${later.id}';

  String get dateLabel => '${earlier.dateLabel} – ${later.dateLabel}';

  Map<String, Object?> toJson() => {
    'location': location.toJson(),
    'earlier': earlier.toJson(),
    'later': later.toJson(),
  };

  factory ImageComparison.fromJson(Map<String, dynamic> json) {
    final location = json['location'];
    final earlier = json['earlier'];
    final later = json['later'];
    if (location is! Map<String, dynamic> ||
        earlier is! Map<String, dynamic> ||
        later is! Map<String, dynamic>) {
      throw const FormatException('Neplatné uložené porovnanie.');
    }

    final first = SatelliteImage.fromJson(earlier);
    final second = SatelliteImage.fromJson(later);
    if (first.id == second.id || !first.day.isBefore(second.day)) {
      throw const FormatException('Porovnanie vyžaduje dva rôzne dátumy.');
    }

    return ImageComparison(
      location: SatelliteLocation.fromJson(location),
      earlier: first,
      later: second,
    );
  }
}
