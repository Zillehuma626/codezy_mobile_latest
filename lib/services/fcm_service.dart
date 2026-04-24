import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'local_notification_service.dart';

/// Top-level background message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // On mobile: show via local notification plugin for channel/styling control.
  // On web: the service worker handles background display.
  if (!kIsWeb) {
    await LocalNotificationService.instance.showFromRemoteMessage(message);
  }
}

/// Manages Firebase Cloud Messaging: permissions, token lifecycle,
/// and foreground message handling.
class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? _currentToken;

  String? get currentToken => _currentToken;

  /// VAPID key for web push — generate from Firebase Console →
  /// Project Settings → Cloud Messaging → Web Push certificates.
  /// Replace this value with your own VAPID key.
  static const _vapidKey =
      'BJO4EB21wpvKC3fiOiakvZVmLyK60wBTPTNqp87fGoP1YLIZxKow3CsqRapvK4q5orH3qk5xk2D3JFRjFNtWnPw';

  /// Call once after Firebase.initializeApp().
  Future<void> init() async {
    // Register the background handler (no-op on web, handled by service worker)
    if (!kIsWeb) {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }

    // Request permissions (iOS + Android 13+ + browser)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint('[FCM] Permission status: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('[FCM] Notifications permission denied');
      return;
    }

    // Get FCM token — on web we must pass the VAPID key
    if (kIsWeb) {
      _currentToken = await _messaging.getToken(vapidKey: _vapidKey);
    } else {
      _currentToken = await _messaging.getToken();
    }
    debugPrint('[FCM] Token: $_currentToken');

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      _currentToken = newToken;
      _onTokenRefresh?.call(newToken);
    });

    // Foreground messages → show notification
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // When user taps a notification while app is in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was opened from a terminated-state notification
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  /// Callback for token refresh — set by NotificationProvider.
  void Function(String)? _onTokenRefresh;
  set onTokenRefresh(void Function(String) callback) => _onTokenRefresh = callback;

  /// Callback for notification tap — set by NotificationProvider.
  void Function(Map<String, dynamic>)? onNotificationTap;

  /// Get the platform string for FCM token registration.
  String get platformName {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      default:
        return 'android';
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint('[FCM] Foreground message: ${message.notification?.title}');
    LocalNotificationService.instance.showFromRemoteMessage(message);
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('[FCM] Notification tapped: ${message.data}');
    onNotificationTap?.call(message.data.cast<String, dynamic>());
  }
}
