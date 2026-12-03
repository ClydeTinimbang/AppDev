import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'smart_dashboard_channel',
      'Smart Dashboard',
      channelDescription: 'Reminders and test notifications',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
  }

  static Future<void> studyReminder() => _plugin.show(
        1,
        'Study Reminder',
        'Time to review your notes and study for your next exam.',
        _details,
      );

  static Future<void> assignmentReminder() => _plugin.show(
        2,
        'Assignment Reminder',
        'You have an assignment due soon. Check your tasks.',
        _details,
      );

  /// Shows one now and repeats it every day.
  static Future<void> dailyCheckIn() async {
    await _plugin.show(
      3,
      'Daily Check-In',
      'Daily check-in reminder is on. Stay on track today!',
      _details,
    );
    await _plugin.periodicallyShow(
      4,
      'Daily Check-In',
      'How is your day going? Open the dashboard to check in.',
      RepeatInterval.daily,
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> test() => _plugin.show(
        5,
        'Test Notification',
        'Your Smart Dashboard notifications are working.',
        _details,
      );
}
