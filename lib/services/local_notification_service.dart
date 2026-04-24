import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;
// ignore: avoid_web_libraries_in_flutter
import 'web_notification_stub.dart' if (dart.library.html) 'web_notification_impl.dart' as web_notif;

/// Manages flutter_local_notifications on mobile and browser
/// Notification API on web: channel setup, showing immediate
/// notifications, and scheduling deadline reminders.
class LocalNotificationService {
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Tracks scheduled web timers so they can be cancelled.
  final Map<int, Timer> _webTimers = {};

  /// Android notification channel for lab-related notifications.
  static const _labChannel = AndroidNotificationChannel(
    'codezy_labs',
    'Lab Notifications',
    description: 'Notifications for new labs and deadline reminders',
    importance: Importance.high,
  );

  /// Reminder channel for deadline alerts.
  static const _reminderChannel = AndroidNotificationChannel(
    'codezy_reminders',
    'Deadline Reminders',
    description: 'Reminders before lab deadlines',
    importance: Importance.high,
  );

  /// Call once at app startup.
  Future<void> init() async {
    if (kIsWeb) {
      // On web, request browser notification permission
      web_notif.requestPermission();
      return;
    }

    // Initialize timezone database
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: _onTap,
    );

    // Create channels on Android
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(_labChannel);
      await androidPlugin.createNotificationChannel(_reminderChannel);
    }
  }

  /// Show a notification immediately from an FCM RemoteMessage.
  Future<void> showFromRemoteMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title'] ?? 'Codezy';
    final body = notification?.body ?? message.data['message'] ?? '';

    if (kIsWeb) {
      web_notif.showNotification(title, body);
      return;
    }

    await _plugin.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _labChannel.id,
          _labChannel.name,
          channelDescription: _labChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data['notificationId'] ?? '',
    );
  }

  /// Schedule a deadline reminder at a specific time.
  ///
  /// [id] must be unique per reminder. Use deterministic IDs per lab+offset
  /// so duplicates are avoided and cancellation is easy.
  Future<void> scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    final now = DateTime.now();
    if (scheduledTime.isBefore(now)) return;

    if (kIsWeb) {
      // On web, use a Timer to fire a browser notification at the right time.
      // This only works while the tab is open.
      _webTimers[id]?.cancel();
      final delay = scheduledTime.difference(now);
      _webTimers[id] = Timer(delay, () {
        web_notif.showNotification(title, body);
        _webTimers.remove(id);
      });
      debugPrint('[Reminder-Web] Scheduled id=$id in ${delay.inMinutes}m');
      return;
    }

    final tzTime = tz.TZDateTime.from(scheduledTime, tz.local);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tzTime,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _reminderChannel.id,
          _reminderChannel.name,
          channelDescription: _reminderChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: null,
    );

    final delay = scheduledTime.difference(now);
    debugPrint('[Reminder] Scheduled id=$id at $scheduledTime (in ${delay.inMinutes}m)');
  }

  /// Cancel a scheduled reminder by its ID.
  Future<void> cancelReminder(int id) async {
    if (kIsWeb) {
      _webTimers[id]?.cancel();
      _webTimers.remove(id);
      return;
    }
    await _plugin.cancel(id);
    debugPrint('[Reminder] Cancelled id=$id');
  }

  /// Cancel all scheduled reminders.
  Future<void> cancelAll() async {
    if (kIsWeb) {
      for (final timer in _webTimers.values) {
        timer.cancel();
      }
      _webTimers.clear();
      return;
    }
    await _plugin.cancelAll();
  }

  void _onTap(NotificationResponse response) {
    debugPrint('[LocalNotification] Tapped: ${response.payload}');
    _tapCallback?.call(response.payload ?? '');
  }

  void Function(String notificationId)? _tapCallback;
  set onTap(void Function(String) callback) => _tapCallback = callback;
}
