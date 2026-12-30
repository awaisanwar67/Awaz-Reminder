import '../models/reminder.dart';
import '../models/stats.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class ReminderRepository {
  ReminderRepository(this._storage, this._notifications);

  final StorageService _storage;
  final NotificationService _notifications;
  List<Reminder> _items = [];

  List<Reminder> get all => List.unmodifiable(_items);
  Stats get stats => _storage.loadStats();

  Reminder? byId(int id) {
    for (final r in _items) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> load() async => _items = _storage.loadReminders();

  Future<void> save(Reminder r) async {
    final i = _items.indexWhere((e) => e.id == r.id);
    if (i == -1) {
      _items.add(r);
    } else {
      _items[i] = r;
    }
    await _persist(r);
  }

  Future<void> setEnabled(Reminder r, bool enabled) =>
      save(r.copyWith(enabled: enabled));

  Future<void> delete(Reminder r) async {
    _items.removeWhere((e) => e.id == r.id);
    await _notifications.cancel(r);
    await _storage.saveReminders(_items);
  }

  Future<void> snooze(Reminder r, Duration d) => _notifications.snooze(r, d);

  Future<Stats> markDone(Reminder r) async {
    await _notifications.cancelSnooze(r);
    final now = DateTime.now();
    final today = _fmt(now);
    final yesterday = _fmt(now.subtract(const Duration(days: 1)));
    final old = _storage.loadStats();
    final streak = old.lastDone == today
        ? old.streak
        : (old.lastDone == yesterday ? old.streak + 1 : 1);
    final s =
        Stats(completed: old.completed + 1, streak: streak, lastDone: today);
    await _storage.saveStats(s);
    return s;
  }

  Future<void> _persist(Reminder r) async {
    await _storage.saveReminders(_items);
    if (r.enabled) {
      await _notifications.schedule(r);
    } else {
      await _notifications.cancel(r);
    }
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
