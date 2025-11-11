import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'dart:html' as html; // web-only

class NotificationServices {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  // Stream for incoming messages (foreground and opened-app events)
  final StreamController<RemoteMessage> _onMessageController =
      StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get onMessageStream => _onMessageController.stream;

  Future<void> initNotifications() async {
    debugPrint('🔔 [NotificationServices] initNotifications() called');
    
    // Request user permission (iOS)
    debugPrint('🔔 [NotificationServices] Requesting notification permission...');
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('✅ [NotificationServices] User granted notification permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      debugPrint('⚠️ [NotificationServices] User granted provisional notification permission');
    } else {
      debugPrint('❌ [NotificationServices] User denied notification permission');
    }

    // Ensure auto-init is enabled (helps in some cases where token isn't generated)
    try {
      await _firebaseMessaging.setAutoInitEnabled(true);
      if (kDebugMode) debugPrint('✅ Auto-init for FCM enabled');
    } catch (e) {
      if (kDebugMode) debugPrint('❌ setAutoInitEnabled error: $e');
    }

    // Get FCM token (wrapped with try/catch to show errors)
    try {
      String? token = await _firebaseMessaging.getToken();
      debugPrint('📱 FCM Token retrieved: $token');
    } catch (e, st) {
      debugPrint('❌ Failed to get FCM token: $e');
      debugPrint('Stack trace: $st');
    }

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📲 [Foreground] Message received: ${message.notification?.title}');
      _handleMessage(message);
      // forward to UI listeners
      try {
        _onMessageController.add(message);
        debugPrint('✅ Message added to UI stream');
      } catch (e) {
        debugPrint('❌ onMessageStream add error: $e');
      }
    });

    // Handle background message tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📭 [App Opened] Message tapped: ${message.notification?.title}');
      _handleMessage(message);
      // deliver opened-app messages to listeners as well
      try {
        _onMessageController.add(message);
        debugPrint('✅ Opened app message added to UI stream');
      } catch (e) {
        debugPrint('❌ onMessageStream add error: $e');
      }
    });

    // Handle terminated state (app closed)
    RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('🔄 [Terminated] App launched from notification: ${initialMessage.messageId}');
      _handleMessage(initialMessage);
    } else {
      debugPrint('ℹ️ No initial message (app started normally)');
    }
    
    debugPrint('✅ [NotificationServices] initNotifications() completed successfully');
  }

  void _handleMessage(RemoteMessage message) {
    debugPrint('📋 [Message Details]');
    debugPrint('  Title: ${message.notification?.title}');
    debugPrint('  Body: ${message.notification?.body}');
    debugPrint('  Data: ${message.data}');
  }

  Future<String?> getFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      if (kDebugMode) debugPrint('📱 getFCMToken() -> $token');
      return token;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ getFCMToken error: $e');
      return null;
    }
  }

  Future<String?> getWebFCMToken(String vapidPublicKey) async {
    if (!kIsWeb) return null;

    // Request browser permission (will prompt the user)
    final permission = await html.Notification.requestPermission();
    if (permission != 'granted') {
      debugPrint('Notification permission not granted: $permission');
      return null;
    }

    try {
      // Pass the public VAPID key here
      final token = await FirebaseMessaging.instance.getToken(vapidKey: vapidPublicKey);
      debugPrint('Web FCM token: $token');
      return token;
    } catch (e, st) {
      debugPrint('Error getting web FCM token: $e\n$st');
      return null;
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      debugPrint('✅ Subscribed to topic: $topic');
    } catch (e) {
      debugPrint('❌ Failed to subscribe to topic $topic: $e');
    }
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      debugPrint('✅ Unsubscribed from topic: $topic');
    } catch (e) {
      debugPrint('❌ Failed to unsubscribe from topic $topic: $e');
    }
  }

  /// Close internal streams; call this from app shutdown if desired.
  void dispose() {
    try {
      _onMessageController.close();
      debugPrint('✅ NotificationServices disposed');
    } catch (e) {
      debugPrint('❌ Error closing onMessageController: $e');
    }
  }
}