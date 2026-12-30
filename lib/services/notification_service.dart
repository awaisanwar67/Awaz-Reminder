import 'package:awaz_reminder/models/reminder.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();

  void Function(int reminderId)? onSelect;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Awaz wale reminders',
      importance: Importance.max,
      priority: Priority.high,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
      playSound: true,
    ),
    iOS: DarwinNotificationDetails(presentSound: true, presentAlert: true),
  );

  Future<int?> init() async {
    tzdata.initializeTimeZones();
    final dynamic info = await FlutterTimezone.getLocalTimezone();
    final String tzName = info is String ? info : info.identifier as String;
    tz.setLocalLocation(tz.getLocation(tzName));

    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (r) {
        final id = int.tryParse(r.payload ?? '');
        if (id != null) onSelect?.call(id);
      },
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    await android?.requestExactAlarmsPermission();

    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      return int.tryParse(launch!.notificationResponse?.payload ?? '');
    }
    return null;
  }

  int _nid(int reminderId, int slot) => reminderId * 10 + slot;

  tz.TZDateTime _nextInstance(Reminder r, int dayIndex) {
    final now = tz.TZDateTime.now(tz.local);
    var d =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, r.hour, r.minute);
    while (d.weekday != dayIndex + 1 || d.isBefore(now)) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  Future<void> schedule(Reminder r) async {
    await cancel(r);
    for (var i = 0; i < 7; i++) {
      if (!r.days[i]) continue;
      await _plugin.zonedSchedule(
        _nid(r.id, i),
        r.title,
        r.message,
        _nextInstance(r, i),
        _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: '${r.id}',
      );
    }
  }

  Future<void> snooze(Reminder r, Duration after) => _plugin.zonedSchedule(
        _nid(r.id, 7),
        r.title,
        r.message,
        tz.TZDateTime.now(tz.local).add(after),
        _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        payload: '${r.id}',
      );

  Future<void> cancelSnooze(Reminder r) => _plugin.cancel(_nid(r.id, 7));

  Future<void> cancel(Reminder r) async {
    for (var i = 0; i < 8; i++) {
      await _plugin.cancel(_nid(r.id, i));
    }
  }
}
