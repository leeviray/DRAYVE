import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Setup dasar Push Notification (FCM) untuk Android.
class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> init() async {
    if (kIsWeb) return;

    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('FCM permission: ${settings.authorizationStatus}');

      await FirebaseMessaging.instance.subscribeToTopic('drayve_discussions');
      debugPrint('Subscribed to drayve_discussions');

      final token = await _messaging.getToken();
      debugPrint('FCM Token: $token');

      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('FCM Token (refresh): $newToken');
      });

      // Pesan masuk saat aplikasi sedang dibuka (foreground).
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM onMessage: ${message.notification?.title}');
        debugPrint('FCM body: ${message.notification?.body}');
        if (message.data.isNotEmpty) {
          debugPrint('FCM data: ${message.data}');
        }
      });
    } catch (e) {
      debugPrint('FCM init error: $e');
    }
  }
}
