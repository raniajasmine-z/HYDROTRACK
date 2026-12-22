import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class Db {
  static DocumentReference<Map<String, dynamic>> get user => FirebaseFirestore
      .instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid);

  static CollectionReference<Map<String, dynamic>> get logs =>
      user.collection('logs');
}

class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails('water', 'Water reminders',
        importance: Importance.high, priority: Priority.high),
  );

  static Future<void> init() => _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher')));

  static Future<bool> allowed() async =>
      await _plugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission() ??
          false;

  static Future<void> test() => _plugin.show(
      2, 'HydroTrack', 'Time to drink some water!', _details);

  // 0 minutes turns reminders off
  static Future<void> schedule(int minutes) async {
    await _plugin.cancelAll();
    if (minutes == 0) return;
    await _plugin.periodicallyShowWithDuration(1, 'HydroTrack',
        'Time to drink some water!', Duration(minutes: minutes), _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
  }
}

// fire-and-forget writes also work offline; errors are shown to the user
void save(BuildContext context, Future<Object?> write) {
  final messenger = ScaffoldMessenger.of(context);
  write.then((_) {}, onError: (e) {
    messenger.showSnackBar(SnackBar(content: Text('Could not save: $e')));
  });
}

void snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
