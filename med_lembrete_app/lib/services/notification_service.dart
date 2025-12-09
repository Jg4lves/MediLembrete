import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notif =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);

    await _notif.initialize(settings);

    final android = _notif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        'medicines_channel',
        'Medicines Notifications',
        description: 'Notificações de medicamentos',
        importance: Importance.high,
      ),
    );

    await android?.requestNotificationsPermission();
  }

  static Future<void> showNow(int id, String title, String body) async {
    await _notif.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicines_channel',
          'Medicines Notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  static Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required TimeOfDay horario,
  }) async {
    final now = DateTime.now();

    DateTime schedule = DateTime(
      now.year,
      now.month,
      now.day,
      horario.hour,
      horario.minute,
    );

    if (schedule.isBefore(now)) {
      schedule = schedule.add(const Duration(days: 1));
    }

    final delay = schedule.difference(now);

    await Workmanager().registerOneOffTask(
      "task_$id",
      "med_daily_notif",
      initialDelay: delay,
      inputData: {"id": id, "title": title, "body": body},
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  }

  static Future<void> cancelTask(int id) async {
    // Cancela a task no WorkManager
    await Workmanager().cancelByUniqueName("task_$id");

    // Cancela a notificação local
    await _notif.cancel(id);
  }

  static Future<void> cancelMultipleTasks(List<int> ids) async {
    for (final id in ids) {
      await cancelTask(id);
    }
  }
}
