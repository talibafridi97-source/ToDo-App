import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    // ✅ Initialize timezone database
    tz_data.initializeTimeZones();

    try {
      // ✅ Handle both String and Object return types from different flutter_timezone versions
      dynamic loc = await FlutterTimezone.getLocalTimezone();
      String timeZoneName = (loc is String) ? loc : loc.toString();
      
      tz.setLocalLocation(tz.getLocation(timeZoneName));
      debugPrint("✅ Timezone initialized: $timeZoneName");
    } catch (e) {
      tz.setLocalLocation(tz.getLocation('UTC'));
      debugPrint("⚠️ Could not get local timezone, defaulting to UTC: $e");
    }

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        debugPrint("Notification clicked: ${details.id}");
      },
    );

    // ✅ Request permissions for Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    // ✅ Request Exact Alarm permission for Android 12+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  /// Schedule a notification at a specific date/time with sound and vibration.
  static Future<void> scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduledDate,
  ) async {
    final tz.TZDateTime scheduledTz =
        tz.TZDateTime.from(scheduledDate, tz.local);

    // ✅ Enhanced notification details with sound, vibration, and full-screen intent
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminder_channel',
        'Task Reminders',
        channelDescription:
            'Plays a sound and shows a notification to remind you about your tasks',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
        playSound: true,  // ✅ Plays the device's default notification sound
        enableVibration: true,
        visibility: NotificationVisibility.public,
        fullScreenIntent: true,
        category: AndroidNotificationCategory.reminder,
      ),
    );

    // Try exact alarm first; if permission denied, fall back to inexact
    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTz,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint("✅ Notification scheduled (exact): $id at $scheduledTz");
    } catch (e) {
      debugPrint("⚠️ Exact alarm failed: $e. Re-requesting permission...");
      
      // Attempt to request permission if it failed due to missing exact alarm permission
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestExactAlarmsPermission();

      try {
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          scheduledTz,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        debugPrint("✅ Notification scheduled (fallback to inexact): $id at $scheduledTz");
      } catch (e2) {
        debugPrint("❌ All scheduling attempts failed for $id: $e2");
      }
    }
  }

  /// Show an immediate notification (useful for testing).
  static Future<void> showInstantNotification(
      int id, String title, String body) async {
    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'task_reminder_channel',
        'Task Reminders',
        channelDescription: 'Plays a sound and shows a notification',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,  // ✅ Plays the device's default notification sound
        enableVibration: true,
      ),
    );

    await _notificationsPlugin.show(id, title, body, details);
  }

  /// Cancel a previously scheduled notification.
  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
    debugPrint("🔕 Notification cancelled: $id");
  }

  /// Cancel all pending notifications.
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
    debugPrint("🔕 All notifications cancelled");
  }
}

