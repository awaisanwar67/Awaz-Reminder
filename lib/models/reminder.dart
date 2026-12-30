class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    required this.hour,
    required this.minute,
    required this.days,
    required this.message,
    this.language = 'ur-PK',
    this.enabled = true,
  });

  final int id;
  final String title;
  final int hour;
  final int minute;
  final List<bool> days;
  final String message;
  final String language;
  final bool enabled;

  static const dayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static int newId() => DateTime.now().millisecondsSinceEpoch % 100000000;

  Reminder copyWith({
    String? title,
    int? hour,
    int? minute,
    List<bool>? days,
    String? message,
    String? language,
    bool? enabled,
  }) =>
      Reminder(
        id: id,
        title: title ?? this.title,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        days: days ?? this.days,
        message: message ?? this.message,
        language: language ?? this.language,
        enabled: enabled ?? this.enabled,
      );

  String get timeLabel {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m ${hour >= 12 ? 'PM' : 'AM'}';
  }

  DateTime? nextOccurrence([DateTime? from]) {
    final now = from ?? DateTime.now();
    for (var offset = 0; offset <= 7; offset++) {
      final c = DateTime(now.year, now.month, now.day + offset, hour, minute);
      if (days[c.weekday - 1] && c.isAfter(now)) return c;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'hour': hour,
        'minute': minute,
        'days': days,
        'message': message,
        'language': language,
        'enabled': enabled,
      };

  factory Reminder.fromJson(Map<String, dynamic> j) => Reminder(
        id: j['id'] as int,
        title: j['title'] as String,
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        days: (j['days'] as List).map((e) => e as bool).toList(),
        message: j['message'] as String,
        language: j['language'] as String? ?? 'ur-PK',
        enabled: j['enabled'] as bool? ?? true,
      );
}
