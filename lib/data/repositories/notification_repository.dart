import 'dart:convert';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/app_notification.dart';

/// Handles all notification-related API calls.
class NotificationRepository {
  final ApiClient _api;

  NotificationRepository(this._api);

  /// Fetch all notifications for the authenticated user.
  Future<List<AppNotification>> getNotifications({int limit = 50, int skip = 0}) async {
    final response = await _api.get(
      '${ApiConstants.notifications}?limit=$limit&skip=$skip',
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final list = data is List ? data : (data['notifications'] ?? []);
      return list.map<AppNotification>((j) => AppNotification.fromJson(j)).toList();
    }
    throw Exception('Failed to load notifications');
  }

  /// Get unread notification count.
  Future<int> getUnreadCount() async {
    final response = await _api.get(ApiConstants.unreadCount);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['count'] ?? data['unreadCount'] ?? 0;
    }
    return 0;
  }

  /// Mark a single notification as read.
  Future<bool> markAsRead(String notificationId) async {
    final response = await _api.patch(ApiConstants.markRead(notificationId));
    return response.statusCode == 200;
  }

  /// Register FCM token with the backend.
  Future<void> saveFcmToken(String studentId, String token, {String platform = 'android'}) async {
    await _api.post(
      ApiConstants.saveFcmToken(studentId),
      body: {'token': token, 'platform': platform},
    );
  }

  /// Remove FCM token from backend (on logout).
  Future<void> removeFcmToken(String studentId, String token) async {
    await _api.delete(
      ApiConstants.removeFcmToken(studentId),
      body: {'token': token},
    );
  }
}
