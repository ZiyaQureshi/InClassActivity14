import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class FCMService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize({
    required void Function(RemoteMessage message, String source) onData,
  }) async {
    // 🔐 Request permission
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    debugPrint('Permission: ${settings.authorizationStatus}');

    // 📩 Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Foreground message: ${message.data}');
      onData(message, 'onMessage');
    });

    // 📲 When notification is tapped (background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('Opened from background: ${message.data}');
      onData(message, 'onMessageOpenedApp');
    });

    // 🚀 When app is opened from terminated
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('Opened from terminated: ${initialMessage.data}');
      onData(initialMessage, 'getInitialMessage');
    }
  }

  // 📱 Get device token
  Future<String?> getToken() async {
    String? token = await _messaging.getToken();
    debugPrint('FCM TOKEN: $token');
    return token;
  }
}