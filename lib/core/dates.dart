import 'package:material_ui/material_ui.dart';

/// Strips the time part so dates can be compared and stored as calendar days.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Today's date with no time part.
DateTime currentDay() => dateOnly(DateTime.now());

/// Adds calendar days. Safe across daylight-saving changes, unlike adding a
/// `Duration(days: n)`.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Whole calendar days from [from] to [to] (negative if [to] is earlier).
int daysBetween(DateTime from, DateTime to) =>
    (dateOnly(to).difference(dateOnly(from)).inHours / 24).round();

const weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "Today", "Yesterday", or e.g. "Mon, Dec 9".
String formatDay(DateTime day) {
  final ago = daysBetween(day, DateTime.now());
  if (ago == 0) return 'Today';
  if (ago == 1) return 'Yesterday';
  return '${_weekdays[day.weekday - 1]}, ${_months[day.month - 1]} ${day.day}';
}

/// e.g. "7:05 AM".
String formatClock(int hour, int minute) {
  final h = hour % 12 == 0 ? 12 : hour % 12;
  final m = minute.toString().padLeft(2, '0');
  return '$h:$m ${hour < 12 ? 'AM' : 'PM'}';
}

String formatTime(DateTime t) => formatClock(t.hour, t.minute);

String formatTimeOfDay(TimeOfDay t) => formatClock(t.hour, t.minute);

/// Storage format for [TimeOfDay]: "HH:mm".
String timeToJson(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

TimeOfDay? timeFromJson(Object? value) {
  if (value is! String) return null;
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  return TimeOfDay(hour: h, minute: m);
}
