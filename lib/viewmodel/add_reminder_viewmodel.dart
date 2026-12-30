import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';
import '../services/tts_service.dart';

class AddReminderViewModel extends ChangeNotifier {
  AddReminderViewModel(this._repo, this._tts,
      {Reminder? editing, this.userName = 'Awais'})
      : _editing = editing {
    if (editing != null) {
      title = editing.title;
      time = TimeOfDay(hour: editing.hour, minute: editing.minute);
      days = List.of(editing.days);
      message = editing.message;
      language = editing.language;
      messageEdited = true;
    } else {
      message = _defaultMessage();
    }
  }

  final ReminderRepository _repo;
  final TtsService _tts;
  final Reminder? _editing;
  final String userName;

  String title = '';
  TimeOfDay time = const TimeOfDay(hour: 7, minute: 0);
  List<bool> days = [true, true, true, true, true, false, false];
  String message = '';
  String language = 'ur-PK';
  bool messageEdited = false;
  String? error;

  bool get isEditing => _editing != null;
  int get hour12 => time.hour % 12 == 0 ? 12 : time.hour % 12;
  bool get isPm => time.hour >= 12;

  String _defaultMessage() =>
      '$userName, aap ki ${title.isEmpty ? 'class' : title} ka time ho chuka hai.';

  void setTitle(String v) {
    title = v;
    if (!messageEdited) message = _defaultMessage();
    notifyListeners();
  }

  void setMessage(String v) {
    message = v;
    messageEdited = true;
  }

  void setTime(TimeOfDay t) {
    time = t;
    notifyListeners();
  }

  void setPm(bool pm) {
    final h = time.hour % 12 + (pm ? 12 : 0);
    time = TimeOfDay(hour: h, minute: time.minute);
    notifyListeners();
  }

  void toggleDay(int i) {
    days[i] = !days[i];
    notifyListeners();
  }

  // 0 = Roz, 1 = Mon se Fri, 2 = Weekend
  static const _presets = [
    [true, true, true, true, true, true, true],
    [true, true, true, true, true, false, false],
    [false, false, false, false, false, true, true],
  ];

  void applyPreset(int p) {
    days = List.of(_presets[p]);
    notifyListeners();
  }

  int? get activePreset {
    for (var p = 0; p < _presets.length; p++) {
      var same = true;
      for (var i = 0; i < 7; i++) {
        if (days[i] != _presets[p][i]) same = false;
      }
      if (same) return p;
    }
    return null;
  }

  void setLanguage(String l) {
    language = l;
    notifyListeners();
  }

  Future<void> preview() => _tts.speak(message, language: language);
  Future<void> stopPreview() => _tts.stop();

  Future<bool> save() async {
    if (title.trim().isEmpty) {
      error = 'Reminder ka naam likhein';
    } else if (!days.any((d) => d)) {
      error = 'Kam az kam ek din chunein';
    } else if (message.trim().isEmpty) {
      error = 'Bolne wala text likhein';
    } else {
      error = null;
    }
    if (error != null) {
      notifyListeners();
      return false;
    }
    final r = Reminder(
      id: _editing?.id ?? Reminder.newId(),
      title: title.trim(),
      hour: time.hour,
      minute: time.minute,
      days: days,
      message: message.trim(),
      language: language,
    );
    await _repo.save(r);
    return true;
  }
}
