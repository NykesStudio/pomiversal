import '../l10n/language.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

abstract class SessionNotifications {
  bool get supported;
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<void> schedule(DateTime deadline, {required bool focus});
  Future<void> cancel();
}

class LocalSessionNotifications implements SessionNotifications {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const _id = 410;
  bool _initialized = false;
  @override
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> initialize() async {
    if (!supported || _initialized) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_orbit'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!supported) return false;
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission() ?? false;
      if (granted &&
          !(await android?.canScheduleExactNotifications() ?? false)) {
        await android?.requestExactAlarmsPermission();
      }
      return granted;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: false, sound: true) ??
        false;
  }

  @override
  Future<void> schedule(DateTime deadline, {required bool focus}) async {
    if (!supported) return;
    await initialize();
    if (!deadline.isAfter(DateTime.now())) return;
    var exact = true;
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (!(await android?.areNotificationsEnabled() ?? false)) {
        throw StateError(
          l('Bildirim izni kapalı.', 'Notification permission is off.'),
        );
      }
      exact = await android?.canScheduleExactNotifications() ?? false;
    }
    await _plugin.zonedSchedule(
      id: _id,
      title: focus
          ? l('Bir adım daha keşfettin ✦', 'One more step explored ✦')
          : l('Yeni koordinatlar hazır', 'New destinations await'),
      body: focus
          ? l(
              'Keşif tamamlandı. Dünya’ya hoş geldin! Şimdi evinde dinlenme zamanı.',
              'Exploration complete. Welcome back to Earth! It is time to rest at home.',
            )
          : l(
              'Dünya’daki dinlenme tamamlandı. Hazırsan yeni bir keşfe çıkalım.',
              'Your rest on Earth is over. Let’s explore again when you are ready.',
            ),
      // A one-shot absolute UTC instant avoids device timezone/DST ambiguity.
      scheduledDate: tz.TZDateTime.from(deadline.toUtc(), tz.UTC),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'aethel_sessions',
          l('Oturum bitişleri', 'Session completions'),
          channelDescription: l(
            'Odak ve mola süreleri tamamlandığında haber verir.',
            'Alerts you when focus sessions and breaks end.',
          ),
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_stat_orbit',
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
      androidScheduleMode: exact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel() async {
    if (supported && _initialized) await _plugin.cancel(id: _id);
  }
}
