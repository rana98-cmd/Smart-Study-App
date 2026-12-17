import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../utils/app_constants.dart';

/// Wraps Firebase Cloud Messaging (FCM).
/// It only talks to the SDK; what to show on screen is decided by the controller.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  bool _started = false;

  /// FCM on the web needs a VAPID key and a service worker, so this
  /// project uses push on Android and in-app live notifications everywhere.
  bool get isSupported => !kIsWeb;

  /// Asks permission, subscribes to the students topic and starts listening.
  /// Returns this device's FCM token (or null if push is not available).
  Future<String?> start({
    required void Function(String title, String body) onForeground,
    required void Function() onOpened,
  }) async {
    if (!isSupported || _started) return null;
    _started = true;

    try {
      final messaging = FirebaseMessaging.instance;

      // Android 13+ shows the "Allow notifications?" dialog here
      await messaging.requestPermission();

      final token = await messaging.getToken();
      await messaging.subscribeToTopic(AppConstants.studentsTopic);

      // App is open: FCM does not show a system notification, so we show a banner
      _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification != null) {
          onForeground(notification.title ?? 'Notification', notification.body ?? '');
        }
      });

      // User tapped a notification while the app was in the background
      _onOpenedSub = FirebaseMessaging.onMessageOpenedApp.listen((_) => onOpened());

      // User tapped a notification while the app was closed
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) onOpened();

      return token;
    } catch (e) {
      debugPrint('FCM setup failed: $e');
      return null;
    }
  }

  /// Called on logout
  Future<void> stop() async {
    await _onMessageSub?.cancel();
    await _onOpenedSub?.cancel();
    _onMessageSub = null;
    _onOpenedSub = null;

    if (isSupported && _started) {
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(AppConstants.studentsTopic);
      } catch (e) {
        debugPrint('FCM unsubscribe failed: $e');
      }
    }
    _started = false;
  }
}
