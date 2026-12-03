import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/emergency_contacts_card.dart';
import '../widgets/location_card.dart';
import '../widgets/nav_tile.dart';
import '../widgets/notifications_card.dart';
import '../widgets/profile_card.dart';
import 'analytics_page.dart';
import 'cloud_tasks_page.dart';
import 'security_center_page.dart';

class SmartDashboardPage extends StatelessWidget {
  const SmartDashboardPage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Dashboard')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const ProfileCard(),
          const SizedBox(height: 12),
          const LocationCard(),
          const SizedBox(height: 12),
          const EmergencyContactsCard(),
          const SizedBox(height: 12),
          NavTile(
            icon: Icons.cloud_sync,
            title: 'Cloud Tasks',
            onTap: () => _open(context, const CloudTasksPage()),
          ),
          const SizedBox(height: 12),
          const NotificationsCard(),
          const SizedBox(height: 12),
          NavTile(
            icon: Icons.security,
            title: 'Security Center',
            onTap: () => _open(context, const SecurityCenterPage()),
          ),
          const SizedBox(height: 12),
          NavTile(
            icon: Icons.insert_chart,
            title: 'Dashboard Analytics',
            onTap: () => _open(context, const AnalyticsPage()),
          ),
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: AppState.instance,
            builder: (context, _) => NavTile(
              icon: Icons.access_time,
              title: 'Last Sync Time',
              subtitle: formatDateTime(AppState.instance.lastSync),
            ),
          ),
        ],
      ),
    );
  }
}
