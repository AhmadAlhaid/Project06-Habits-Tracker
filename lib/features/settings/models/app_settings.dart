import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';

class AppSettings {
  const AppSettings({
    this.sound = true,
    this.haptics = true,
    this.reminders = true,
    this.morning = const TimeOfDay(hour: 8, minute: 0),
    this.evening = const TimeOfDay(hour: 20, minute: 0),
  });

  final bool sound;
  final bool haptics;

  /// Daily check-in notifications (morning plan, evening nudge, and each
  /// habit's own reminder).
  final bool reminders;
  final TimeOfDay morning;
  final TimeOfDay evening;

  AppSettings copyWith({
    bool? sound,
    bool? haptics,
    bool? reminders,
    TimeOfDay? morning,
    TimeOfDay? evening,
  }) => AppSettings(
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
    reminders: reminders ?? this.reminders,
    morning: morning ?? this.morning,
    evening: evening ?? this.evening,
  );

  Map<String, Object?> toJson() => {
    'sound': sound,
    'haptics': haptics,
    'reminders': reminders,
    'morning': timeToJson(morning),
    'evening': timeToJson(evening),
  };

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
    sound: json['sound'] as bool? ?? true,
    haptics: json['haptics'] as bool? ?? true,
    reminders: json['reminders'] as bool? ?? true,
    morning:
        timeFromJson(json['morning']) ?? const TimeOfDay(hour: 8, minute: 0),
    evening:
        timeFromJson(json['evening']) ?? const TimeOfDay(hour: 20, minute: 0),
  );
}
