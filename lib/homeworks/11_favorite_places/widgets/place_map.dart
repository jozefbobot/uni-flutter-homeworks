import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class PlaceMap extends StatelessWidget {
  const PlaceMap({
    super.key,
    required this.center,
    required this.marker,
    this.onSelect,
  });

  final LatLng center;
  final LatLng? marker;
  final ValueChanged<LatLng>? onSelect;

  @override
  Widget build(BuildContext context) {
    final markerPosition = marker;
    final select = onSelect;

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 14,
        onTap: select == null ? null : (_, position) => select(position),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'sk.ukf.favorite_places',
        ),
        if (markerPosition != null)
          MarkerLayer(
            markers: [
              Marker(
                point: markerPosition,
                width: 48,
                height: 48,
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.redAccent,
                  size: 40,
                ),
              ),
            ],
          ),
        const SimpleAttributionWidget(
          source: Text(
            'OpenStreetMap contributors',
            style: TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }
}
