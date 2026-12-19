import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'deadline_reminders.dart';

/// Notifications dans la barre du téléphone (paquet flutter_local_notifications).
/// Elles sont programmées sur le téléphone lui-même : elles arrivent même si
/// l'app est fermée ou sans Internet, et sont reprogrammées après un redémarrage.
class PhoneNotifications implements NotificationScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'khotwa_deadlines',
      'Dates limites',
      channelDescription: 'Rappels des dates limites des actualités sauvegardées',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<bool> _init() async {
    if (_ready) return true;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
    );
    _ready = true;
    return true;
  }

  @override
  Future<void> schedule({required int id, required String title, required String body, required DateTime when}) async {
    if (!await _init()) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      // L'heure locale du téléphone, convertie en instant précis.
      scheduledDate: tz.TZDateTime.from(when, tz.UTC),
      notificationDetails: _details,
      // « Inexact » : pas besoin de l'autorisation spéciale « alarmes exactes ».
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancelAll() async {
    if (!await _init()) return;
    await _plugin.cancelAll();
  }

  @override
  Future<void> requestPermission() async {
    if (!await _init()) return;
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }
}
