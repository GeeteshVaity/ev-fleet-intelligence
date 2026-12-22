import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class StationLocationPickerScreen extends StatefulWidget {
  const StationLocationPickerScreen({
    super.key,
    required this.initialCenter,
    this.initialSelection,
  });

  final LatLng initialCenter;
  final LatLng? initialSelection;

  @override
  State<StationLocationPickerScreen> createState() =>
      _StationLocationPickerScreenState();
}

class _StationLocationPickerScreenState
    extends State<StationLocationPickerScreen> {
  late LatLng? _selectedLocation = widget.initialSelection;

  @override
  Widget build(BuildContext context) {
    final selectedLocation = _selectedLocation;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select station location'),
        actions: [
          TextButton.icon(
            onPressed: selectedLocation == null
                ? null
                : () => Navigator.of(context).pop(selectedLocation),
            icon: const Icon(Icons.check_rounded),
            label: const Text('Use pin'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: widget.initialCenter,
              initialZoom: widget.initialSelection == null ? 4.5 : 15,
              onTap: (_, point) {
                setState(() {
                  _selectedLocation = point;
                });
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName:
                    'com.geeteshvaity.evfleet.chargingprovider',
                maxZoom: 19,
              ),
              if (selectedLocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: selectedLocation,
                      width: 48,
                      height: 48,
                      alignment: Alignment.bottomCenter,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 46,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  '© OpenStreetMap contributors',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedLocation == null
                          ? 'Tap the map to place a pin.'
                          : 'Pinned location: '
                                '${selectedLocation.latitude.toStringAsFixed(6)}, '
                                '${selectedLocation.longitude.toStringAsFixed(6)}',
                    ),
                    if (selectedLocation == null) ...[
                      const SizedBox(height: 4),
                      const Text('You can move the map and tap again.'),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
