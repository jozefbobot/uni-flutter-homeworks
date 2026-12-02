class SatelliteLocation {
  const SatelliteLocation({
    required this.name,
    required this.region,
    required this.west,
    required this.south,
    required this.east,
    required this.north,
  });

  final String name;
  final String region;
  final double west;
  final double south;
  final double east;
  final double north;

  String get bbox => '$west,$south,$east,$north';

  Map<String, Object> toJson() => {
    'name': name,
    'region': region,
    'bounds': [west, south, east, north],
  };

  factory SatelliteLocation.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final region = json['region'];
    if (name is String && region is String) {
      if (json['bounds'] case [num west, num south, num east, num north]
          when west >= -180 &&
              east <= 180 &&
              west < east &&
              south >= -90 &&
              north <= 90 &&
              south < north) {
        return SatelliteLocation(
          name: name,
          region: region,
          west: west.toDouble(),
          south: south.toDouble(),
          east: east.toDouble(),
          north: north.toDouble(),
        );
      }
    }
    throw const FormatException('Neplatná uložená lokalita.');
  }
}

const satelliteLocations = [
  SatelliteLocation(
    name: 'Nitra',
    region: 'Slovensko',
    west: 18.035,
    south: 48.278,
    east: 18.167,
    north: 48.344,
  ),
  SatelliteLocation(
    name: 'Bratislava',
    region: 'Slovensko',
    west: 17.036,
    south: 48.105,
    east: 17.180,
    north: 48.177,
  ),
  SatelliteLocation(
    name: 'Vysoké Tatry',
    region: 'Slovensko',
    west: 20.035,
    south: 49.113,
    east: 20.235,
    north: 49.211,
  ),
  SatelliteLocation(
    name: 'Benátky',
    region: 'Taliansko',
    west: 12.245,
    south: 45.382,
    east: 12.409,
    north: 45.468,
  ),
];

enum SatellitePeriod {
  threeMonths('Posledných 90 dní', 90),
  oneYear('Posledný rok', 365),
  threeYears('Posledné tri roky', 1095);

  const SatellitePeriod(this.label, this.days);

  final String label;
  final int days;
}
