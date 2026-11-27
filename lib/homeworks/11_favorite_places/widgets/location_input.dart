import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart' as device_location;

import '../models/place.dart';
import '../screens/map.dart';
import '../services/address_service.dart';
import 'place_map.dart';

class LocationInput extends StatefulWidget {
  const LocationInput({super.key, required this.onSelectLocation});

  final ValueChanged<PlaceLocation> onSelectLocation;

  @override
  State<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;
  bool _isGettingLocation = false;

  Future<LatLng> _getCurrentCoordinates() async {
    final service = device_location.Location();
    if (!await service.serviceEnabled() && !await service.requestService()) {
      throw Exception('Location services are turned off.');
    }

    var permission = await service.hasPermission();
    if (permission == device_location.PermissionStatus.denied) {
      permission = await service.requestPermission();
    }
    if (permission != device_location.PermissionStatus.granted &&
        permission != device_location.PermissionStatus.grantedLimited) {
      throw Exception(
        'Allow location access in Settings or select on the map.',
      );
    }

    final position = await service.getLocation().timeout(
      const Duration(seconds: 15),
    );
    return LatLng(position.latitude, position.longitude);
  }

  Future<void> _chooseLocation(Future<LatLng?> Function() choosePoint) async {
    if (_isGettingLocation) return;
    setState(() => _isGettingLocation = true);

    try {
      final point = await choosePoint();
      if (!mounted || point == null) return;

      final address = await resolveAddress(point.latitude, point.longitude);
      if (!mounted) return;

      final location = PlaceLocation(
        latitude: point.latitude,
        longitude: point.longitude,
        address: address,
      );
      setState(() => _pickedLocation = location);
      widget.onSelectLocation(location);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not get the location: $error')),
      );
    } finally {
      if (mounted) setState(() => _isGettingLocation = false);
    }
  }

  Future<void> _selectOnMap() {
    return _chooseLocation(
      () => Navigator.of(context).push<LatLng>(
        MaterialPageRoute(
          builder: (context) =>
              MapScreen(location: _pickedLocation, isSelecting: true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = _pickedLocation;
    final point = location == null
        ? null
        : LatLng(location.latitude, location.longitude);
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          height: 150,
          width: double.infinity,
          alignment: Alignment.center,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceContainer,
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(16),
          ),
          child: _isGettingLocation
              ? const CircularProgressIndicator()
              : point == null
              ? const Text('No location chosen.')
              : IgnorePointer(
                  child: PlaceMap(
                    key: ValueKey(point),
                    center: point,
                    marker: point,
                  ),
                ),
        ),
        if (location != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(location.address, textAlign: TextAlign.center),
          ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: _isGettingLocation
                  ? null
                  : () => _chooseLocation(_getCurrentCoordinates),
              icon: const Icon(Icons.my_location),
              label: const Text('Get Current Location'),
            ),
            TextButton.icon(
              onPressed: _isGettingLocation ? null : _selectOnMap,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Select on Map'),
            ),
          ],
        ),
      ],
    );
  }
}
