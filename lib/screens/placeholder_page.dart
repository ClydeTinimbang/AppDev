import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.outline),
            const SizedBox(height: 12),
            const Text('Coming soon',
                style: TextStyle(fontSize: 16, color: AppColors.subtext)),
          ],
        ),
      ),
    );
  }
}
