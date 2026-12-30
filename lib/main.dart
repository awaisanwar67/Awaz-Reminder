import 'package:awaz_reminder/utils/alarm_speaker.dart';
import 'package:awaz_reminder/view/home_screen.dart';
import 'package:awaz_reminder/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'repositories/reminder_repository.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'services/tts_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AlarmSpeaker.init();
  // Services
  final storage = StorageService();
  await storage.init();
  final notifications = NotificationService();
  final launchReminderId = await notifications.init();
  final tts = TtsService();

  // Repository
  final repo = ReminderRepository(storage, notifications);

  runApp(
    MultiProvider(
      providers: [
        Provider<ReminderRepository>.value(value: repo),
        Provider<NotificationService>.value(value: notifications),
        Provider<TtsService>.value(value: tts),
        ChangeNotifierProvider(create: (_) => HomeViewModel(repo)),
      ],
      child: MaterialApp(
        title: 'Awaz Reminder',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: HomeScreen(launchReminderId: launchReminderId),
      ),
    ),
  );
}
