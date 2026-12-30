import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/reminder.dart';
import '../repositories/reminder_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repo);

  final ReminderRepository _repo;
  Timer? _ticker;
  String? _lastFiredKey;
  final _due = StreamController<Reminder>.broadcast();

  final String userName = 'Awais';
  bool isLoading = true;

  /// Jab app khuli ho aur reminder ka waqt aa jaye
  Stream<Reminder> get onDue => _due.stream;

  List<Reminder> get reminders => _repo.all;

  Reminder? get nextReminder {
    Reminder? best;
    DateTime? bestTime;
    for (final r in _repo.all.where((e) => e.enabled)) {
      final t = r.nextOccurrence();
      if (t != null && (bestTime == null || t.isBefore(bestTime))) {
        best = r;
        bestTime = t;
      }
    }
    return best;
  }

  String get countdown {
    final t = nextReminder?.nextOccurrence();
    if (t == null) return '';
    final diff = t.difference(DateTime.now());
    if (diff.inMinutes < 1) return 'Abhi';
    if (diff.inHours >= 24) return '${diff.inDays} din';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    return h > 0 ? '$h ghanta $m min' : '$m min';
  }

  Future<void> init() async {
    await _repo.load();
    isLoading = false;
    notifyListeners();
    _ticker = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer _) {
    final now = DateTime.now();
    for (final r in _repo.all.where((e) => e.enabled)) {
      if (r.days[now.weekday - 1] &&
          r.hour == now.hour &&
          r.minute == now.minute) {
        final key =
            '${r.id}-${now.year}${now.month}${now.day}-${now.hour}${now.minute}';
        if (key != _lastFiredKey) {
          _lastFiredKey = key;
          _due.add(r);
        }
      }
    }
    if (now.second == 0) notifyListeners(); // countdown refresh
  }

  Future<void> toggle(Reminder r) async {
    await _repo.setEnabled(r, !r.enabled);
    notifyListeners();
  }

  Future<void> delete(Reminder r) async {
    await _repo.delete(r);
    notifyListeners();
  }

  void refresh() => notifyListeners();

  Reminder? findById(int id) => _repo.byId(id);

  @override
  void dispose() {
    _ticker?.cancel();
    _due.close();
    super.dispose();
  }
}
