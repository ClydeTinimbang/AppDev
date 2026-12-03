import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../utils/format.dart';
import '../widgets/nav_tile.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Analytics')),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          final synced = state.tasks.where((t) => t.synced).length;
          final status = state.lastSync == null
              ? 'Not configured'
              : 'Synced $synced of ${state.tasks.length} task(s) - '
                  '${formatDateTime(state.lastSync)}';
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              NavTile(
                icon: Icons.cloud,
                title: 'Cloud Sync Status',
                subtitle: status,
              ),
            ],
          );
        },
      ),
    );
  }
}
