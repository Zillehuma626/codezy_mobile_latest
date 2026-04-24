import 'package:web/web.dart' as web;

/// Request browser notification permission.
void requestPermission() {
  web.Notification.requestPermission();
}

/// Show a browser notification.
void showNotification(String title, String body) {
  if (web.Notification.permission == 'granted') {
    web.Notification(
      title,
      web.NotificationOptions(body: body, icon: '/icons/Icon-192.png'),
    );
  }
}
