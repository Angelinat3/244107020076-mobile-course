import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../routes.dart';

final FlutterLocalNotificationsPlugin _local =
    FlutterLocalNotificationsPlugin();
String? pendingDeepLink;

String routeFromMessage(Map<String, dynamic> data) {
  final raw = data['route']?.toString() ?? AppRoutes.home;
  if (raw.isEmpty) return AppRoutes.home;
  return raw.startsWith('/') ? raw : '/$raw';
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Runs in background isolate: NEVER touch BuildContext or Riverpod here.
  debugPrint('Background message received: ${message.messageId}');
}

class PushService {
  static void registerBackgroundHandler() {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  static Future<bool> requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  static Future<void> initLocalNotifications({
    void Function(String route)? onSelectRoute,
  }) async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _local.initialize(
      settings: const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (response) {
        final route = response.payload;
        if (route != null && route.isNotEmpty) {
          pendingDeepLink = route;
          onSelectRoute?.call(route);
        }
      },
    );
  }

  static Future<String?> initFcmToken({
    required Future<void> Function(String token) onToken,
  }) async {
    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await onToken(token);
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      await onToken(newToken);
    });

    await FirebaseMessaging.instance.subscribeToTopic('campus-announcement');
    return token;
  }

  static void listenForegroundAndBackground(void Function(String route) go) {
    // 1. Foreground: tampilkan banner lokal secara manual
    FirebaseMessaging.onMessage.listen((message) async {
      final route = routeFromMessage(message.data);
      const androidDetails = AndroidNotificationDetails(
        'announcement',
        'Campus Announcements',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _local.show(
        id: message.hashCode,
        title: message.notification?.title ?? 'Campus Announcement',
        body: message.notification?.body ?? '',
        notificationDetails: NotificationDetails(android: androidDetails),
        payload: route,
      );
    });

    // 2. Background -> user tap banner
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      go(routeFromMessage(message.data));
    });
  }

  static Future<void> handleTerminated(void Function(String route) go) async {
    // 3. Terminated -> app dibuka dari notifikasi
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      go(routeFromMessage(initial.data));
      return;
    }
    if (pendingDeepLink != null) {
      final route = pendingDeepLink!;
      pendingDeepLink = null;
      go(route);
    }
  }
}
