import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';

/// How a habit is tracked each day.
enum HabitKind {
  /// Done once a day (e.g. "Workout").
  daily,

  /// Done several times a day, up to a target (e.g. "8 glasses of water").
  count,
}

/// Icons a habit can use, keyed by a stable name that is saved to storage.
/// (Saving the key rather than the icon's code point keeps icon tree-shaking
/// working in release builds.)
const habitIcons = <String, IconData>{
  'check': Icons.check_circle,
  'water': Icons.water_drop,
  'book': Icons.menu_book,
  'fitness': Icons.fitness_center,
  'meditate': Icons.self_improvement,
  'run': Icons.directions_run,
  'walk': Icons.directions_walk,
  'sleep': Icons.bedtime,
  'food': Icons.restaurant,
  'pill': Icons.medication,
  'code': Icons.code,
  'music': Icons.music_note,
};

const habitColors = <Color>[
  Colors.indigo,
  Colors.blue,
  Colors.teal,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.pink,
  Colors.purple,
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.color,
    this.kind = HabitKind.daily,
    int target = 1,
    this.reminder,
    DateTime? createdAt,
    Iterable<DateTime>? log,
  }) : target = kind == HabitKind.daily ? 1 : target.clamp(2, 99),
       createdAt = dateOnly(createdAt ?? DateTime.now()),
       _log = [...?log]..sort() {
    _reindex();
  }

  final String id;
  final String name;
  final String iconKey;
  final Color color;
  final HabitKind kind;

  /// Check-ins needed for a day to count as done. Always 1 for [HabitKind.daily].
  final int target;

  /// Optional time of day for a personal reminder notification.
  final TimeOfDay? reminder;
  final DateTime createdAt;

  /// Every check-in, with its time, oldest first.
  final List<DateTime> _log;

  /// Check-ins per calendar day, rebuilt from [_log] after every change.
  final Map<DateTime, int> _perDay = {};

  IconData get icon => habitIcons[iconKey] ?? Icons.check_circle;
  List<DateTime> get log => List.unmodifiable(_log);
  int get totalCheckIns => _log.length;

  /// "Once a day" or "8× a day".
  String get frequencyLabel =>
      kind == HabitKind.daily ? 'Once a day' : '$target× a day';

  int countOn(DateTime day) => _perDay[dateOnly(day)] ?? 0;
  bool isDoneOn(DateTime day) => countOn(day) >= target;
  double progressOn(DateTime day) =>
      (countOn(day) / target).clamp(0.0, 1.0).toDouble();

  /// Records one check-in at [at]. Returns false if that day's target was
  /// already met, so nothing changed.
  bool checkIn(DateTime at) {
    if (isDoneOn(at)) return false;
    _log.add(at);
    _changed();
    return true;
  }

  /// Removes the latest check-in on [day]. Returns false if there was none.
  bool undoCheckIn(DateTime day) {
    final d = dateOnly(day);
    final i = _log.lastIndexWhere((t) => dateOnly(t) == d);
    if (i < 0) return false;
    _log.removeAt(i);
    _changed();
    return true;
  }

  /// Marks a whole day as done (filling it up to [target]) or clears it.
  /// Used to fix up past days from the 7-day dots.
  void setDone(DateTime day, bool done) {
    final d = dateOnly(day);
    _log.removeWhere((t) => dateOnly(t) == d);
    if (done) {
      for (var i = 0; i < target; i++) {
        _log.add(DateTime(d.year, d.month, d.day, 12, i));
      }
    }
    _changed();
  }

  /// Consecutive done days ending today, or yesterday if today isn't done
  /// yet (the streak is still "alive" until the day ends).
  int get currentStreak {
    var day = currentDay();
    if (!isDoneOn(day)) day = addDays(day, -1);
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int get bestStreak {
    final days = [
      for (final e in _perDay.entries)
        if (e.value >= target) e.key,
    ]..sort();
    var best = 0, run = 0;
    DateTime? prev;
    for (final d in days) {
      run = prev != null && addDays(prev, 1) == d ? run + 1 : 1;
      if (run > best) best = run;
      prev = d;
    }
    return best;
  }

  /// Share of days done over the last [days] days, from 0 to 1. Days before
  /// the habit was created don't count against it.
  double completionRate(int days) {
    final today = currentDay();
    var day = addDays(today, -(days - 1));
    if (day.isBefore(createdAt)) day = createdAt;
    var total = 0, done = 0;
    while (!day.isAfter(today)) {
      total++;
      if (isDoneOn(day)) done++;
      day = addDays(day, 1);
    }
    return total == 0 ? 0 : done / total;
  }

  /// Copy with new settings, keeping the id, creation date and history.
  Habit copyWith({
    String? name,
    String? iconKey,
    Color? color,
    HabitKind? kind,
    int? target,
    TimeOfDay? Function()? reminder,
  }) => Habit(
    id: id,
    name: name ?? this.name,
    iconKey: iconKey ?? this.iconKey,
    color: color ?? this.color,
    kind: kind ?? this.kind,
    target: target ?? this.target,
    reminder: reminder != null ? reminder() : this.reminder,
    createdAt: createdAt,
    log: _log,
  );

  void _changed() {
    _log.sort();
    _reindex();
  }

  void _reindex() {
    _perDay.clear();
    for (final t in _log) {
      final d = dateOnly(t);
      _perDay[d] = (_perDay[d] ?? 0) + 1;
    }
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'icon': iconKey,
    'color': color.toARGB32(),
    'kind': kind.name,
    'target': target,
    'reminder': reminder == null ? null : timeToJson(reminder!),
    'createdAt': createdAt.toIso8601String(),
    'log': [for (final t in _log) t.toIso8601String()],
  };

  factory Habit.fromJson(Map<String, Object?> json) => Habit(
    id: json['id'] as String,
    name: json['name'] as String,
    iconKey: json['icon'] as String? ?? 'check',
    color: Color(json['color'] as int? ?? Colors.indigo.toARGB32()),
    kind: HabitKind.values.asNameMap()[json['kind']] ?? HabitKind.daily,
    target: json['target'] as int? ?? 1,
    reminder: timeFromJson(json['reminder']),
    createdAt: DateTime.tryParse(json['createdAt'] as String? ?? ''),
    log: [
      for (final t in (json['log'] as List? ?? const []))
        ?DateTime.tryParse(t as String),
    ],
  );
}

/// Sample habits with a few weeks of history, for trying the app out.
List<Habit> demoHabits() {
  final today = currentDay();
  final start = addDays(today, -27);

  Habit make(
    String id,
    String name,
    String icon,
    Color color,
    List<int> doneDaysAgo, {
    HabitKind kind = HabitKind.daily,
    int target = 1,
    int todayCount = 0,
    TimeOfDay? reminder,
  }) {
    final h = Habit(
      id: 'demo-$id',
      name: name,
      iconKey: icon,
      color: color,
      kind: kind,
      target: target,
      reminder: reminder,
      createdAt: start,
    );
    for (final ago in doneDaysAgo) {
      h.setDone(addDays(today, -ago), true);
    }
    for (var i = 0; i < todayCount; i++) {
      h.checkIn(today.add(Duration(hours: 8 + i)));
    }
    return h;
  }

  final mostDays = [
    for (var i = 1; i < 28; i++)
      if (i % 5 != 3) i,
  ];
  return [
    make(
      'water',
      'Drink water',
      'water',
      Colors.blue,
      mostDays,
      kind: HabitKind.count,
      target: 8,
      todayCount: 5,
    ),
    make('read', 'Read 20 minutes', 'book', Colors.orange, [
      1, 2, 3, 5, 6, 8, 9, 10, 11, 15, 16, 20, //
    ], reminder: const TimeOfDay(hour: 21, minute: 0)),
    make('workout', 'Workout', 'fitness', Colors.red, [
      2, 4, 6, 9, 11, 13, 16, 18, 20, 23, 25, //
    ], todayCount: 1),
    make('meditate', 'Meditate', 'meditate', Colors.teal, [1, 2, 7, 8, 14]),
  ];
}
