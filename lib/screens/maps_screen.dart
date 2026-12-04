import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/location_service.dart';
import '../services/map_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  static const _fallback = LatLng(14.5995, 120.9842); // Manila default

  static const _placeStyles = <String, ({IconData icon, Color color})>{
    'Home': (
      icon: Icons.home,
      color: Color(0xFF2E7D32),
    ),
    'School': (
      icon: Icons.school,
      color: Color(0xFFEF6C00),
    ),
    'Workplace': (
      icon: Icons.work,
      color: Color(0xFF6A1B9A),
    ),
  };

  final MapController _controller = MapController();

  LatLng? _me;
  String? _error;
  String? _tileError;

  bool _loading = true;
  bool _mapReady = false;
  String? _placing;

  @override
  void initState() {
    super.initState();
    _locate();
  }

  Future<void> _locate() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final position = await LocationService.getCurrentPosition();
      if (!mounted) return;

      final me = LatLng(position.latitude, position.longitude);

      setState(() {
        _me = me;
      });

      if (_mapReady) {
        _controller.move(me, 16);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  List<LatLng> get _allPoints => [
        if (_me != null) _me!,
        for (final p in AppState.instance.places.values) LatLng(p.lat, p.lng),
      ];

  void _showAll() {
    final points = _allPoints;
    if (points.isEmpty || !_mapReady) return;

    if (points.length == 1) {
      _controller.move(points.first, 16);
      return;
    }

    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        padding: const EdgeInsets.all(80),
        maxZoom: 17,
      ),
    );
  }

  Future<void> _onMapTap(LatLng point) async {
    final name = _placing;
    if (name == null) return;

    await AppState.instance.setPlace(
      name,
      point.latitude,
      point.longitude,
    );

    if (!mounted) return;

    setState(() {
      _placing = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name pin set to target position.'),
      ),
    );
  }

  Future<void> _pinCurrentLocation(String placeName) async {
    if (_me == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Locating your GPS position first...')),
      );
      await _locate();
    }
    if (_me != null) {
      await AppState.instance.setPlace(
        placeName,
        _me!.latitude,
        _me!.longitude,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$placeName pin updated to current location.')),
        );
      }
    }
  }

  void _showInfo(String name, LatLng point) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final style = _placeStyles[name];
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    style?.icon ?? Icons.location_on,
                    color: style?.color ?? AppColors.maroon,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Coordinates: ${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 15, color: AppColors.subtext),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        MapService.openGoogleMaps(
                          lat: point.latitude,
                          lng: point.longitude,
                          query: '$name (${point.latitude},${point.longitude})',
                        );
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Google Maps'),
                    ),
                  ),
                  if (_placeStyles.containsKey(name)) ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        await AppState.instance.removePlace(name);
                        messenger.showSnackBar(
                          SnackBar(content: Text('$name pin removed.')),
                        );
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Remove'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Marker _pin({
    required LatLng point,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Marker(
      point: point,
      width: 110,
      height: 80,
      alignment: Alignment.topCenter,
      child: GestureDetector(
        onTap: () => _showInfo(label, point),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            Icon(
              icon,
              color: color,
              size: 38,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final center = _me ?? _fallback;

    final markers = <Marker>[
      for (final e in state.places.entries)
        _pin(
          point: LatLng(e.value.lat, e.value.lng),
          label: e.key,
          icon: _placeStyles[e.key]?.icon ?? Icons.place,
          color: _placeStyles[e.key]?.color ?? AppColors.maroon,
        ),
      if (_me != null)
        _pin(
          point: _me!,
          label: 'You are here',
          icon: Icons.my_location,
          color: const Color(0xFF1565C0),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Map & Pinned Places'),
        actions: [
          IconButton(
            tooltip: 'Center on my location',
            icon: const Icon(Icons.my_location),
            onPressed: () {
              setState(() {
                _tileError = null;
              });
              _locate();
            },
          ),
          IconButton(
            tooltip: 'Show all markers',
            icon: const Icon(Icons.zoom_out_map),
            onPressed: _showAll,
          ),
          IconButton(
            tooltip: 'Open in Google Maps',
            icon: const Icon(Icons.open_in_new),
            onPressed: () {
              MapService.openGoogleMaps(
                lat: _me?.latitude,
                lng: _me?.longitude,
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return Stack(
            children: [
              FlutterMap(
                mapController: _controller,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 16,
                  onMapReady: () {
                    _mapReady = true;
                    if (_me != null) {
                      _controller.move(_me!, 16);
                    }
                  },
                  onTap: (tapPosition, point) {
                    _onMapTap(point);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.my_app',
                    maxZoom: 19,
                    errorTileCallback: (tile, error, stackTrace) {
                      if (_tileError != null) return;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _tileError =
                                'Map tiles could not load. Check network connection.';
                          });
                        }
                      });
                    },
                  ),
                  MarkerLayer(
                    markers: markers,
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                        onTap: () {
                          launchUrl(
                            Uri.parse('https://openstreetmap.org/copyright'),
                            mode: LaunchMode.externalApplication,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),

              // Loading & error notices
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      if (_loading)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Locating GPS position...'),
                              ],
                            ),
                          ),
                        ),
                      if (_error != null)
                        Card(
                          color: const Color(0xFFFFEBEE),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(_error!),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Pin place controls bottom sheet card
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _placing == null
                                ? 'Select a place pin, then tap the map or use "Pin Here":'
                                : 'Tap anywhere on the map to set location for $_placing',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final e in _placeStyles.entries) ...[
                                ChoiceChip(
                                  avatar: Icon(
                                    e.value.icon,
                                    size: 18,
                                    color: e.value.color,
                                  ),
                                  label: Text(e.key),
                                  selected: _placing == e.key,
                                  selectedColor: AppColors.blush,
                                  onSelected: (selected) {
                                    setState(() {
                                      _placing = selected ? e.key : null;
                                    });
                                  },
                                ),
                              ],
                            ],
                          ),
                          if (_placing != null) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _pinCurrentLocation(_placing!),
                                icon: const Icon(Icons.my_location),
                                label: Text('Pin My Location as $_placing'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
