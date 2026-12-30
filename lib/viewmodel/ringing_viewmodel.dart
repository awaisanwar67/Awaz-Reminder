import 'dart:async';

import 'package:awaz_reminder/models/reminder.dart';
import 'package:awaz_reminder/models/stats.dart';
import 'package:flutter/foundation.dart';

import '../repositories/reminder_repository.dart';
import '../services/tts_service.dart';

class RingingViewModel extends ChangeNotifier {
  RingingViewModel(this._repo, this._tts, this.reminder);

  final ReminderRepository _repo;
  final TtsService _tts;
  final Reminder reminder;
  Timer? _repeat;
  bool isSpeaking = false;

  /// Screen khulte hi bolna shuru, phir har 25 second baad dohrana.
  void start() {
    _tts.onSpeaking = (s) {
      isSpeaking = s;
      notifyListeners();
    };
    _speak();
    _repeat = Timer.periodic(const Duration(seconds: 25), (_) => _speak());
  }

  Future<void> _speak() =>
      _tts.speak(reminder.message, language: reminder.language);

  Future<Stats> done() async {
    _repeat?.cancel();
    await _tts.stop();
    return _repo.markDone(reminder);
  }

  Future<void> snooze() async {
    _repeat?.cancel();
    await _tts.stop();
    await _repo.snooze(reminder, const Duration(minutes: 5));
  }

  @override
  void dispose() {
    _repeat?.cancel();
    _tts.onSpeaking = null;
    super.dispose();
  }
}
