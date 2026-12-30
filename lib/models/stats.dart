class Stats {
  const Stats({this.completed = 0, this.streak = 0, this.lastDone});

  final int completed;
  final int streak;
  final String? lastDone;

  Map<String, dynamic> toJson() =>
      {'completed': completed, 'streak': streak, 'lastDone': lastDone};

  factory Stats.fromJson(Map<String, dynamic> j) => Stats(
        completed: j['completed'] as int? ?? 0,
        streak: j['streak'] as int? ?? 0,
        lastDone: j['lastDone'] as String?,
      );
}
