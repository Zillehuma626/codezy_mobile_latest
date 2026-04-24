import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../data/models/app_notification.dart';
import '../data/models/dashboard_data.dart';
import '../data/repositories/notification_repository.dart';
import '../services/fcm_service.dart';
import '../services/deadline_reminder_service.dart';

/// Manages notification state: fetching, unread count, mark-read,
/// FCM token lifecycle, and deadline reminders.
class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repo;
  final FcmService _fcm = FcmService.instance;

  List<AppNotification> _notifications = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _error;
  String? _studentId;
  String? _registeredToken;

  NotificationProvider(ApiClient apiClient)
      : _repo = NotificationRepository(apiClient);

  List<AppNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize FCM, register token with backend, load notifications.
  /// Call after successful login / auto-login.
  Future<void> init(String studentId) async {
    _studentId = studentId;

    // Register FCM token with backend
    final token = _fcm.currentToken;
    if (token != null && token != _registeredToken) {
      try {
        await _repo.saveFcmToken(studentId, token, platform: _fcm.platformName);
        _registeredToken = token;
      } catch (e) {
        debugPrint('[NotificationProvider] Failed to register FCM token: $e');
      }
    }

    // Listen for token refreshes
    _fcm.onTokenRefresh = (newToken) async {
      if (_studentId != null) {
        try {
          await _repo.saveFcmToken(_studentId!, newToken, platform: _fcm.platformName);
          _registeredToken = newToken;
        } catch (e) {
          debugPrint('[NotificationProvider] Token refresh save failed: $e');
        }
      }
    };

    // Listen for notification taps → refresh list
    _fcm.onNotificationTap = (_) => loadNotifications();

    // Load notifications + unread count
    await loadNotifications();
  }

  /// Fetch all notifications from backend.
  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repo.getNotifications(),
        _repo.getUnreadCount(),
      ]);

      _notifications = results[0] as List<AppNotification>;
      _unreadCount = results[1] as int;
    } catch (e) {
      _error = 'Failed to load notifications';
      debugPrint('[NotificationProvider] $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Mark a single notification as read.
  Future<void> markAsRead(String notificationId) async {
    try {
      final success = await _repo.markAsRead(notificationId);
      if (success) {
        final idx = _notifications.indexWhere((n) => n.id == notificationId);
        if (idx != -1 && !_notifications[idx].isRead) {
          _notifications[idx] = _notifications[idx].copyWith(isRead: true);
          _unreadCount = (_unreadCount - 1).clamp(0, _unreadCount);
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('[NotificationProvider] markAsRead error: $e');
    }
  }

  /// Schedule deadline reminders for pending labs.
  Future<void> scheduleReminders(List<Lab> labs) async {
    await DeadlineReminderService.instance.scheduleForLabs(labs);
  }

  /// Cancel reminders for a submitted lab.
  Future<void> cancelLabReminders(String labId) async {
    await DeadlineReminderService.instance.cancelForLab(labId);
  }

  /// Remove FCM token from backend and cancel all reminders (on logout).
  Future<void> cleanup() async {
    if (_studentId != null && _registeredToken != null) {
      try {
        await _repo.removeFcmToken(_studentId!, _registeredToken!);
      } catch (e) {
        debugPrint('[NotificationProvider] Token removal failed: $e');
      }
    }

    await DeadlineReminderService.instance.cancelAll();

    _notifications = [];
    _unreadCount = 0;
    _studentId = null;
    _registeredToken = null;
    notifyListeners();
  }
}
