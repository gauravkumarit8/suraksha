import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/ports.dart';

class WalkReminderTexts {
  const WalkReminderTexts({required this.title, required this.body});
  final String title;
  final String body;
}

/// "Are you safe?" notification at the end of a Safe Walk.
///
/// Uses an inexact alarm on purpose: it needs no special permission and no
/// Play exact-alarm declaration. Android may delay it by a few minutes while
/// the phone is in deep sleep. Tapping it opens the app, and opening the app
/// is what starts the SOS countdown (see SafeWalkEngine.onAppResumed).
class LocalNotificationWalkReminder implements WalkReminder {
  static const int _notificationId = 4101;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Kept up to date by the UI so the notification uses the app language.
  WalkReminderTexts texts = const WalkReminderTexts(
    title: 'Are you safe?',
    body: 'Your Safe Walk time is up. Open Suraksha now.',
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> isAllowed() async {
    try {
      await _init();
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _init();
      return await _android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> schedule(DateTime at) async {
    try {
      await _init();
      if (!at.isAfter(DateTime.now())) return;
      await _plugin.zonedSchedule(
        id: _notificationId,
        title: texts.title,
        body: texts.body,
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'safe_walk_end',
            'Safe Walk reminders',
            channelDescription: 'Tells you when your Safe Walk time is up',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // A missing reminder must never break the walk itself.
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _init();
      await _plugin.cancel(id: _notificationId);
    } catch (_) {}
  }
}
