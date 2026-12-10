import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationChannelHelper {
  static const String dailyChannelId = 'nayza_daily_reminder_v3';
  static const String instantChannelId = 'nayza_instant_v1';

  static Future<void> createChannels(
      FlutterLocalNotificationsPlugin plugin) async {
    final android = plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return;

    const dailyChannel = AndroidNotificationChannel(
      dailyChannelId,
      'Nayza Daily Reminders',
      description: 'Vocabulary practice reminders',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    const instantChannel = AndroidNotificationChannel(
      instantChannelId,
      'Nayza Instant Notifications',
      importance: Importance.max,
    );

    await android.createNotificationChannel(dailyChannel);
    await android.createNotificationChannel(instantChannel);
  }

  static Future<void> initTimezone() async {
    try {
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      final name = tzInfo.identifier;
      tz.setLocalLocation(tz.getLocation(name));
      debugPrint('🔔 [NotificationService] Timezone: $name');
    } catch (e) {
      debugPrint('🔔 [NotificationService] Timezone fallback to UTC: $e');
      tz.setLocalLocation(tz.UTC);
    }
  }

  static tz.TZDateTime nextTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }
}
