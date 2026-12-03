import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'section_card.dart';

/// Shows Current / Previous / Highest values of a 3-axis sensor stream.
class SensorCard extends StatefulWidget {
  const SensorCard({super.key, required this.title, required this.stream});

  final String title;
  final Stream<List<double>> stream;

  @override
  State<SensorCard> createState() => _SensorCardState();
}

class _SensorCardState extends State<SensorCard> {
  StreamSubscription<List<double>>? _sub;
  List<double> _current = [0, 0, 0];
  List<double> _previous = [0, 0, 0];
  final List<double> _highest = [0, 0, 0];
  bool _live = false;

  @override
  void initState() {
    super.initState();
    _sub = widget.stream.listen(
      (v) {
        if (!mounted) return;
        setState(() {
          _previous = _current;
          _current = v;
          for (var i = 0; i < 3; i++) {
            if (v[i].abs() > _highest[i].abs()) _highest[i] = v[i];
          }
          _live = true;
        });
      },
      onError: (_) {
        if (mounted) setState(() => _live = false);
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Widget _row(String axis, int i) {
    const style = TextStyle(fontSize: 18);
    Widget cell(double v) => Expanded(
          child: Text(v.toStringAsFixed(2),
              textAlign: TextAlign.right, style: style),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text('$axis:', style: style)),
          cell(_current[i]),
          cell(_previous[i]),
          cell(_highest[i]),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const head = TextStyle(fontSize: 18);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w600)),
              ),
              Icon(Icons.circle,
                  size: 14, color: _live ? Colors.green : Colors.grey),
              const SizedBox(width: 8),
              Text(_live ? 'Live' : 'No data', style: head),
            ],
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              SizedBox(width: 40),
              Expanded(
                  child: Text('Current', textAlign: TextAlign.right, style: head)),
              Expanded(
                  child: Text('Previous', textAlign: TextAlign.right, style: head)),
              Expanded(
                  child: Text('Highest', textAlign: TextAlign.right, style: head)),
            ],
          ),
          _row('X', 0),
          _row('Y', 1),
          _row('Z', 2),
        ],
      ),
    );
  }
}

/// Compass card using the magnetometer heading.
class CompassCardBody extends StatelessWidget {
  const CompassCardBody({super.key, required this.heading});

  final double? heading;

  static String direction(double h) {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    return dirs[(((h % 360) + 360) % 360 / 45).round() % 8];
  }

  @override
  Widget build(BuildContext context) {
    final text = heading == null
        ? 'Compass not available on this device'
        : '${heading!.toStringAsFixed(0)}°  ${direction(heading!)}';
    return Row(
      children: [
        const Icon(Icons.explore, color: AppColors.subtext, size: 32),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Compass', style: TextStyle(fontSize: 18)),
              const SizedBox(height: 4),
              Text(text,
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.subtext)),
            ],
          ),
        ),
      ],
    );
  }
}
