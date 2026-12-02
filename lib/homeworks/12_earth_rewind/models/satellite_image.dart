class SatelliteImage {
  const SatelliteImage({
    required this.id,
    required this.capturedAt,
    this.cloudCover,
  });

  final String id;
  final DateTime capturedAt;
  final double? cloudCover;

  DateTime get day =>
      DateTime.utc(capturedAt.year, capturedAt.month, capturedAt.day);

  String get dateLabel => '${day.day}. ${day.month}. ${day.year}';

  String get cloudLabel {
    final cloud = cloudCover;
    return cloud == null
        ? 'Oblačnosť scény neznáma'
        : 'Oblačnosť scény ${cloud.round()} %';
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'capturedAt': capturedAt.toIso8601String(),
    'cloudCover': cloudCover,
  };

  factory SatelliteImage.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final rawDate = json['capturedAt'];
    final date = rawDate is String ? DateTime.tryParse(rawDate) : null;
    if (id is! String || id.isEmpty || date == null) {
      throw const FormatException('Neplatná satelitná snímka.');
    }

    final cloud = json['cloudCover'];
    return SatelliteImage(
      id: id,
      capturedAt: date.toUtc(),
      cloudCover: cloud is num && cloud >= 0 && cloud <= 100
          ? cloud.toDouble()
          : null,
    );
  }
}
