import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../widgets/section_card.dart';
import '../widgets/sensor_card.dart';

class DeviceDashboardPage extends StatefulWidget {
  const DeviceDashboardPage({super.key});

  @override
  State<DeviceDashboardPage> createState() => _DeviceDashboardPageState();
}

class _DeviceDashboardPageState extends State<DeviceDashboardPage> {
  final ImagePicker _picker = ImagePicker();
  File? _image;

  late final Stream<List<double>> _movement = accelerometerEventStream(
    samplingPeriod: SensorInterval.uiInterval,
  ).map((e) => [e.x, e.y, e.z]);

  late final Stream<List<double>> _gyro = gyroscopeEventStream(
    samplingPeriod: SensorInterval.uiInterval,
  ).map((e) => [e.x, e.y, e.z]);

  Future<void> _pick(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null && mounted) {
        setState(() => _image = File(picked.path));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not get the photo: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final compassStream = FlutterCompass.events;

    return Scaffold(
      appBar: AppBar(title: const Text('Device Dashboard')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          FilledButton.icon(
            onPressed: () => _pick(ImageSource.camera),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take Photo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Select Photo'),
          ),
          const SizedBox(height: 16),
          const Text('Latest Image', style: TextStyle(fontSize: 16)),
          const SizedBox(height: 6),
          SectionCard(
            padding: _image == null
                ? const EdgeInsets.all(20)
                : EdgeInsets.zero,
            child: _image == null
                ? const Text('No image yet', style: TextStyle(fontSize: 20))
                : Image.file(_image!, fit: BoxFit.cover, width: double.infinity),
          ),
          const SizedBox(height: 12),
          SensorCard(title: 'Movement Data', stream: _movement),
          const SizedBox(height: 12),
          SensorCard(title: 'Gyroscope', stream: _gyro),
          const SizedBox(height: 12),
          SectionCard(
            child: compassStream == null
                ? const CompassCardBody(heading: null)
                : StreamBuilder<CompassEvent>(
                    stream: compassStream,
                    builder: (context, snapshot) =>
                        CompassCardBody(heading: snapshot.data?.heading),
                  ),
          ),
        ],
      ),
    );
  }
}
