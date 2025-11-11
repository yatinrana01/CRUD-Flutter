import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'screens/homescreen.dart';
import 'services/notification_services.dart';

// background handler must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(); // safe ensure for background isolate
  print('Background message received: ${message.messageId}');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e, st) {
    // print initialization error to console for debugging
    print('Firebase.initializeApp error: $e\n$st');
  }

  // init notifications; catch errors so app still shows UI on failure
  try {
    final notificationServices = NotificationServices();
    await notificationServices.initNotifications();
  } catch (e, st) {
    print('Notification init error: $e\n$st');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    // simple ErrorWidget to show exceptions instead of white screen
    ErrorWidget.builder = (FlutterErrorDetails details) {
      return Material(
        child: Center(
          child: Text('Error: ${details.exceptionAsString()}'),
        ),
      );
    };

    return MaterialApp(
      title: 'Project06',
      home: const Homescreen(),
    );
  }
}
