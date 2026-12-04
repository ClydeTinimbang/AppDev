import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../screens/maps_screen.dart';
import '../services/location_service.dart';
import '../services/map_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

class LocationCard extends StatefulWidget {
  const LocationCard({super.key});

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  String _status = 'Press Get Location';
  Position? _position;
  bool _busy = false;

  static const _placeConfigs = [
    ('Home', Icons.home, Color(0xFF2E7D32)),
    ('School', Icons.school, Color(0xFFEF6C00)),
    ('Workplace', Icons.work, Color(0xFF6A1B9A)),
  ];

  Future<void> _getLocation() async {
    setState(() {
      _busy = true;
      _status = 'Getting location...';
    });
    try {
      final p = await LocationService.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _position = p;
        _status = 'Latitude: ${p.latitude.toStringAsFixed(6)}\n'
            'Longitude: ${p.longitude.toStringAsFixed(6)}\n'
            'Accuracy: ${p.accuracy.toStringAsFixed(0)} m';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pinCurrentLocation(String placeName) async {
    Position? p = _position;
    if (p == null) {
      try {
        p = await LocationService.getCurrentPosition();
        _position = p;
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to get location: $e')),
        );
        return;
      }
    }

    await AppState.instance.setPlace(placeName, p.latitude, p.longitude);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$placeName location pinned!')),
    );
  }

  Future<void> _openGoogleMaps() async {
    double? lat = _position?.latitude;
    double? lng = _position?.longitude;

    if (lat == null || lng == null) {
      try {
        final p = await LocationService.getCurrentPosition();
        _position = p;
        lat = p.latitude;
        lng = p.longitude;
      } catch (_) {}
    }

    final opened = await MapService.openGoogleMaps(lat: lat, lng: lng);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  void _openInteractiveMap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const MapsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final places = AppState.instance.places;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Location & Pins',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    tooltip: 'Open Interactive Map',
                    icon: const Icon(Icons.map, color: AppColors.maroon),
                    onPressed: _openInteractiveMap,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(_status, style: const TextStyle(fontSize: 16, height: 1.4)),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              const Text(
                'Pinned Places',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              for (final (name, icon, color) in _placeConfigs) ...[
                Builder(
                  builder: (context) {
                    final place = places[name];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(icon, color: color, size: 26),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  place != null
                                      ? '${place.lat.toStringAsFixed(5)}, ${place.lng.toStringAsFixed(5)}'
                                      : 'Not set yet',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.subtext,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () => _pinCurrentLocation(name),
                            icon: const Icon(Icons.push_pin, size: 16),
                            label: Text(place == null ? 'Pin Here' : 'Update'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: _busy ? null : _getLocation,
                    icon: const Icon(Icons.my_location),
                    label: const Text('Get Location'),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _openInteractiveMap,
                    icon: const Icon(Icons.map),
                    label: const Text('Open Interactive Map'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _openGoogleMaps,
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Google Maps'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
