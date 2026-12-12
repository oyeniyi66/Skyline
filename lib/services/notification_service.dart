import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Sends Skyline's messages to the user: step-goal celebrations, halfway
/// nudges and the daily morning brief. Uses instant local notifications, which
/// fire reliably on every device (no background alarms to be killed by the OS).
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  bool get isReady => _ready;

  Future<void> init() async {
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _plugin.initialize(
        const InitializationSettings(android: android, iOS: ios),
      );

      // Android 13+ needs an explicit notifications permission.
      final android13 =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await android13?.requestNotificationsPermission();

      _ready = true;
    } catch (e) {
      // No notification support (e.g. web/desktop) — stay silent.
      debugPrint('Notifications unavailable: $e');
      _ready = false;
    }
  }

  static const _walkChannel = AndroidNotificationDetails(
    'walk',
    'Walk & steps',
    channelDescription: 'Step-goal celebrations and walking nudges',
    importance: Importance.high,
    priority: Priority.high,
  );

  static const _briefChannel = AndroidNotificationDetails(
    'brief',
    'Daily brief',
    channelDescription: 'Your morning weather & walk greeting',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );

  Future<void> _show(int id, String title, String body,
      AndroidNotificationDetails android) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: android,
          iOS: const DarwinNotificationDetails(),
        ),
      );
    } catch (_) {/* ignore */}
  }

  Future<void> goalReached(int steps, int goal) => _show(
        1,
        '🎉 Goal smashed!',
        'You just hit your $goal step goal. Incredible work today.',
        _walkChannel,
      );

  Future<void> halfway(int steps, int goal) => _show(
        2,
        'Halfway there 💪',
        '$steps steps so far. Only ${goal - steps} more to reach your goal.',
        _walkChannel,
      );

  Future<void> morningBrief(String body) => _show(
        3,
        'Good morning ☀️',
        body,
        _briefChannel,
      );
}
