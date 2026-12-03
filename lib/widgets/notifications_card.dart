import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import 'section_card.dart';

class NotificationsCard extends StatelessWidget {
  const NotificationsCard({super.key});

  Future<void> _run(
      BuildContext context, Future<void> Function() action, String done) async {
    try {
      await action();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(done)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not show notification: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.notifications, color: AppColors.subtext, size: 28),
              SizedBox(width: 20),
              Text('Notifications', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: () => _run(
                context, NotificationService.studyReminder, 'Study reminder sent'),
            child: const Text('Study Reminder'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _run(context,
                NotificationService.assignmentReminder, 'Assignment reminder sent'),
            child: const Text('Assignment Reminder'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => _run(context, NotificationService.dailyCheckIn,
                'Daily check-in reminder set'),
            child: const Text('Daily Check-In Reminder'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () =>
                _run(context, NotificationService.test, 'Test notification sent'),
            child: const Text('Test Notification'),
          ),
        ],
      ),
    );
  }
}
