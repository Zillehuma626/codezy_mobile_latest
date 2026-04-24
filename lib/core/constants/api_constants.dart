import 'package:flutter/foundation.dart' show kIsWeb;

/// Central place for all API configuration.
/// Change [baseUrl] to match your backend server address.
class ApiConstants {
  // Web → localhost, Android emulator → 10.0.2.2, physical device → your LAN IP
  static String get baseUrl =>
      kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000';

  // Auth
  static const String login = '/api/auth/login';
  static const String verify2fa = '/api/auth/verify-2fa';

  // Student
  static String mobileDashboard(String studentId) =>
      '/api/students/$studentId/mobile-dashboard';
  static String studentCourses(String studentId) =>
      '/api/students/$studentId/courses';
  static String courseLabs(String studentId, String courseId) =>
      '/api/students/$studentId/courses/$courseId/labs';
  static String studentProfile(String studentId) =>
      '/api/students/$studentId/profile';
  static String studentAchievements(String studentId) =>
      '/api/students/$studentId/achievements';
  static String gamificationStats(String studentId) =>
      '/api/gamification/stats/$studentId';
  static String labResults(String studentId, String labId) =>
      '/api/students/$studentId/lab-results/$labId';

  // Notifications
  static const String notifications = '/api/notifications';
  static const String unreadCount = '/api/notifications/unread-count';
  static String markRead(String id) => '/api/notifications/$id/read';

  // FCM token
  static String saveFcmToken(String studentId) =>
      '/api/students/$studentId/fcm-token';
  static String removeFcmToken(String studentId) =>
      '/api/students/$studentId/fcm-token';
}
