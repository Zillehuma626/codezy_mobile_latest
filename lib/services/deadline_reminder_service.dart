import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/dashboard_data.dart';
import 'local_notification_service.dart';

/// Schedules and manages deadline reminders for pending labs.
///
/// Uses deterministic notification IDs based on lab ID hash so that:
/// - Duplicate reminders are never created on data reload
/// - Reminders can be cancelled precisely when a lab is submitted
class DeadlineReminderService {
  DeadlineReminderService._();
  static final DeadlineReminderService instance = DeadlineReminderService._();

  static const _scheduledKeyPrefix = 'reminder_scheduled_';

  /// Schedule 5-hour and 1-hour reminders for all pending labs.
  /// Skips labs that are already submitted, expired, or already scheduled.
  Future<void> scheduleForLabs(List<Lab> labs) async {
    final prefs = await SharedPreferences.getInstance();

    for (final lab in labs) {
      // Only schedule for pending (not submitted, not expired)
      if (lab.hasSubmitted || lab.status == 'Expired') continue;

      final deadline = _parseDeadline(lab);
      if (deadline == null) continue;

      final now = DateTime.now();
      if (deadline.isBefore(now)) continue;

      // Check if already scheduled (prevents duplicates on reload)
      final schedKey = '$_scheduledKeyPrefix${lab.id}';
      if (prefs.getBool(schedKey) == true) continue;

      final fiveHourBefore = deadline.subtract(const Duration(hours: 5));
      final oneHourBefore = deadline.subtract(const Duration(hours: 1));

      final id5h = _reminderId(lab.id, 5);
      final id1h = _reminderId(lab.id, 1);

      // Schedule 5-hour reminder
      if (fiveHourBefore.isAfter(now)) {
        await LocalNotificationService.instance.scheduleReminder(
          id: id5h,
          title: '⏰ Lab Reminder',
          body: '${lab.title} (${lab.course}) — 5 hours remaining',
          scheduledTime: fiveHourBefore,
        );
      }

      // Schedule 1-hour reminder
      if (oneHourBefore.isAfter(now)) {
        await LocalNotificationService.instance.scheduleReminder(
          id: id1h,
          title: '⚠️ Final Reminder',
          body: 'Hurry up! ${lab.title} due in 1 hour',
          scheduledTime: oneHourBefore,
        );
      }

      // Mark as scheduled so we don't re-schedule on next reload
      await prefs.setBool(schedKey, true);
      debugPrint('[Deadline] Scheduled reminders for lab: ${lab.title}');
    }
  }

  /// Cancel reminders for a specific lab (e.g., after submission).
  Future<void> cancelForLab(String labId) async {
    await LocalNotificationService.instance.cancelReminder(_reminderId(labId, 5));
    await LocalNotificationService.instance.cancelReminder(_reminderId(labId, 1));

    // Clear the scheduled flag
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_scheduledKeyPrefix$labId');

    debugPrint('[Deadline] Cancelled reminders for lab: $labId');
  }

  /// Cancel all reminders and clear tracking state.
  Future<void> cancelAll() async {
    await LocalNotificationService.instance.cancelAll();
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_scheduledKeyPrefix));
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// Parse deadline DateTime from lab's dueDate + dueTime.
  DateTime? _parseDeadline(Lab lab) {
    if (lab.dueDate == null) return null;
    try {
      final date = DateTime.parse(lab.dueDate!);
      if (lab.dueTime != null && lab.dueTime!.contains(':')) {
        final parts = lab.dueTime!.split(':');
        return DateTime(date.year, date.month, date.day,
            int.parse(parts[0]), int.parse(parts[1]));
      }
      return DateTime(date.year, date.month, date.day, 23, 59);
    } catch (_) {
      return null;
    }
  }

  /// Generate a deterministic notification ID from lab ID + hour offset.
  /// Uses hashCode which is stable within a session. Masked to 31-bit
  /// positive int required by the notification plugin.
  int _reminderId(String labId, int hourOffset) {
    return ('${labId}_${hourOffset}h').hashCode & 0x7FFFFFFF;
  }
}
