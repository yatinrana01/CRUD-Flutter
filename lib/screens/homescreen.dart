import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:project06/screens/NoteScreen.dart';
import 'package:project06/services/firebase_services.dart';
import 'package:project06/services/notification_services.dart';

// firestore
final FirestoreServices firestoreServices = FirestoreServices();
final NotificationServices notificationServices = NotificationServices();

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

TextEditingController notecontroller = TextEditingController();

class _HomescreenState extends State<Homescreen> {
  StreamSubscription<RemoteMessage>? _messageSub;

  @override
  void initState() {
    super.initState();
    debugPrint('🏠 [Homescreen] initState() called');
    
    // listen for incoming messages and show a SnackBar on the home screen
    _messageSub = notificationServices.onMessageStream.listen((message) {
      debugPrint('🏠 [Homescreen] Message received from stream: ${message.notification?.title}');
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          debugPrint('⚠️ [Homescreen] Widget not mounted, skipping SnackBar');
          return;
        }
        final title = message.notification?.title ?? 'Notification';
        final body = message.notification?.body ?? '';
        debugPrint('🏠 [Homescreen] Showing SnackBar: $title - $body');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title: $body')),
        );
      });
    });
    debugPrint('✅ [Homescreen] Message listener attached to onMessageStream');
  }

  @override
  void dispose() {
    debugPrint('🏠 [Homescreen] dispose() called');
    _messageSub?.cancel();
    debugPrint('✅ [Homescreen] Message subscription cancelled');
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("C R U D", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          children: [
            TextField(
              controller: notecontroller,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Note',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                firestoreServices.addnote(notecontroller.text);
              },
              child: Text("Add"),
            ),
            ElevatedButton(
              onPressed: () async {
                // fetch FCM token and show in a SnackBar
                final token = await notificationServices.getFCMToken();
                final message = token == null ? 'FCM token not available' : token;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(message)),
                );
                if (token != null) {
                  // also print to console for verbose logs
                  debugPrint('FCM token (from UI): $token');
                }
              },
              child: const Text('Show FCM Token'),
            ),
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Notescreen()),
                );
              },
              icon: Icon(Icons.arrow_forward),
            ),
          ],
        ),
      ),
    );
  }
}
