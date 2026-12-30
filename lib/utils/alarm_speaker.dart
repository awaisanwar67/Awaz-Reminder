import 'dart:ui';

import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _prefix = 'reminder_text_';

@pragma('vm:entry-point')
Future<void> speakAlarmCallback(int id) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  await prefs.reload(); // main isolate ne jo likha, wo yahan parhein
  final text = prefs.getString('$_prefix$id') ?? 'Reminder';

  final tts = FlutterTts();
  await tts.setLanguage('ur-PK');
  await tts.setSpeechRate(0.5);
  await tts.setVolume(1.0);
  await tts.awaitSpeakCompletion(true);
  await tts.speak(text);
}

class AlarmSpeaker {
  // main() mein ek baar chalayein
  static Future<void> init() async {
    await AndroidAlarmManager.initialize();
  }

  // Ijazaton: exact alarm aur battery optimization
  static Future<void> askPermissions() async {
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }
    if (await Permission.ignoreBatteryOptimizations.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    }
  }

  static Future<int> schedule({
    required DateTime time,
    required String text,
    int? id,
  }) async {
    final alarmId =
        id ?? (DateTime.now().millisecondsSinceEpoch ~/ 1000) % 2000000000;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$alarmId', text);

    await AndroidAlarmManager.oneShotAt(
      time,
      alarmId,
      speakAlarmCallback,
      exact: true,
      wakeup: true,
      allowWhileIdle: true,
      rescheduleOnReboot: true,
    );
    return alarmId;
  }

  static Future<void> cancel(int id) async {
    await AndroidAlarmManager.cancel(id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$id');
  }
}
