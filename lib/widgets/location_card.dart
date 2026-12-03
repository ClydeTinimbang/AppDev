import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';
import '../services/map_service.dart';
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

  /// Open Map goes straight to Google Maps (no in-app map screen).
  Future<void> _openMap() async {
    double? lat = _position?.latitude;
    double? lng = _position?.longitude;

    // No fix yet? Try to get one first, but still open Maps if it fails.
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

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Location',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          Text(_status, style: const TextStyle(fontSize: 17, height: 1.5)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : _getLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Get Location'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _openMap,
            icon: const Icon(Icons.map),
            label: const Text('Open Map'),
          ),
        ],
      ),
    );
  }
}
