import 'dart:convert';

import 'package:awaz_reminder/models/reminder.dart';
import 'package:awaz_reminder/models/stats.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _remindersKey = 'reminders';
  static const _statsKey = 'stats';
  late final SharedPreferences _prefs;

  Future<void> init() async => _prefs = await SharedPreferences.getInstance();

  List<Reminder> loadReminders() {
    final raw = _prefs.getString(_remindersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Reminder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveReminders(List<Reminder> items) => _prefs.setString(
      _remindersKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  Stats loadStats() {
    final raw = _prefs.getString(_statsKey);
    return raw == null
        ? const Stats()
        : Stats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveStats(Stats s) =>
      _prefs.setString(_statsKey, jsonEncode(s.toJson()));
}
