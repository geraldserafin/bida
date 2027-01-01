import 'package:intl/intl.dart';

final _short = DateFormat('d MMM', 'pl');
final _shortYear = DateFormat('d MMM yyyy', 'pl');
final _long = DateFormat('d MMMM', 'pl');
final _longYear = DateFormat('d MMMM yyyy', 'pl');
final _weekday = DateFormat('EEEE', 'pl');
final _weekdayShort = DateFormat('EEE', 'pl');
final _clock = DateFormat('HH:mm', 'pl');

DateTime dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

DateTime _today() => dayOf(DateTime.now());

String _capital(String text) => text[0].toUpperCase() + text.substring(1);

String formatDay(DateTime day) =>
    (day.year == DateTime.now().year ? _short : _shortYear).format(day);

String formatLongDay(DateTime day) =>
    (day.year == DateTime.now().year ? _long : _longYear).format(day);

String formatRange(DateTime from, DateTime to) {
  final year = DateTime.now().year;
  final plain = from.year == to.year && to.year == year;
  return plain
      ? '${_short.format(from)} – ${_short.format(to)}'
      : from.year == to.year
      ? '${_short.format(from)} – ${_shortYear.format(to)}'
      : '${_shortYear.format(from)} – ${_shortYear.format(to)}';
}

String formatTime(DateTime at) => _clock.format(at);

String dayChip(
  DateTime at, {
  required String today,
  required String yesterday,
}) {
  final day = dayOf(at);
  if (day == _today()) return today;
  if (day == _today().subtract(const Duration(days: 1))) return yesterday;
  return formatDay(day);
}

String dayHeader(
  DateTime at, {
  required String today,
  required String yesterday,
}) {
  final day = dayOf(at);
  final ago = _today().difference(day).inDays;
  if (ago == 0) return today;
  if (ago == 1) return yesterday;
  if (ago > 1 && ago < 7) return _capital(_weekday.format(day));
  if (day.year == DateTime.now().year) {
    return '${_weekdayShort.format(day)}, ${_long.format(day)}';
  }
  return _longYear.format(day);
}

double elapsedFraction(DateTime startsOn, DateTime endsOn) {
  final days = dayOf(endsOn).difference(dayOf(startsOn)).inDays + 1;
  final past = _today().difference(dayOf(startsOn)).inDays + 1;
  return days <= 0 ? 1 : (past / days).clamp(0, 1).toDouble();
}

int daysLeft(DateTime endsOn) {
  final left = dayOf(endsOn).difference(_today()).inDays + 1;
  return left < 0 ? 0 : left;
}
