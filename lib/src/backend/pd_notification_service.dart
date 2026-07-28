import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class PDNotificationService {
  PDNotificationService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static const String webVapidKey =
      'BLB1GfhwQGxV5Rqe-ei3VTMJ3CLuxnjmkKqL_UbLzGMbDEP3Z1Ik6KhReUFGQkFiX3bjPRQf7maEvpPahdYyjr4';

  static bool get _hasValidWebVapidKey {
    final String key = webVapidKey.trim();

    return key.isNotEmpty && !key.contains('PASTE_YOUR');
  }

  static Future<String?> setupAndGetToken() async {
    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (kIsWeb) {
        if (!_hasValidWebVapidKey) {
          debugPrint(
            'FCM web token skipped. Add Firebase Web Push certificate key.',
          );

          return null;
        }

        return _messaging.getToken(
          vapidKey: webVapidKey,
        );
      }

      return _messaging.getToken();
    } catch (error) {
      debugPrint('PDNotificationService setupAndGetToken error: $error');
      return null;
    }
  }

  static Stream<String> get tokenRefreshStream {
    return _messaging.onTokenRefresh;
  }

  static Stream<RemoteMessage> get foregroundMessages {
    return FirebaseMessaging.onMessage;
  }

  static Stream<RemoteMessage> get openedMessages {
    return FirebaseMessaging.onMessageOpenedApp;
  }

  static Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
    } catch (error) {
      debugPrint('PDNotificationService deleteToken error: $error');
    }
  }
}