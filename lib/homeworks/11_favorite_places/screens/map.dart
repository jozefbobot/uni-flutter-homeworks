import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../widgets/place_map.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.location, this.isSelecting = false});

  final PlaceLocation? location;
  final bool isSelecting;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _pickedLocation;

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final savedPoint = location == null
        ? null
        : LatLng(location.latitude, location.longitude);
    final selectedPoint = _pickedLocation;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSelecting ? 'Select a Location' : 'Your Location'),
        actions: [
          if (widget.isSelecting)
            IconButton(
              tooltip: 'Confirm location',
              icon: const Icon(Icons.check),
              onPressed: selectedPoint == null
                  ? null
                  : () => Navigator.of(context).pop<LatLng>(selectedPoint),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: PlaceMap(
          center: savedPoint ?? const LatLng(48.3064, 18.0764),
          marker: selectedPoint ?? savedPoint,
          onSelect: widget.isSelecting
              ? (point) => setState(() => _pickedLocation = point)
              : null,
        ),
      ),
    );
  }
}
