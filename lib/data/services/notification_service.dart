import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows gentle local notifications when a Pomodoro session or break ends.
class NotificationService {
  NotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    try {
      await _plugin.initialize(settings: settings);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {
      // Notifications are optional; never block app startup on failure.
    }
  }

  Future<void> showPhaseComplete({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    const androidDetails = AndroidNotificationDetails(
      'pomodoro_timer_channel',
      'Pomodoro Timer',
      channelDescription: 'Alerts when a focus session or break finishes.',
      importance: Importance.high,
      priority: Priority.high,
    );
    try {
      await _plugin.show(
        id: 1001,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(android: androidDetails),
      );
    } catch (_) {
      // Ignore notification failures on unsupported environments (e.g. tests).
    }
  }
}
