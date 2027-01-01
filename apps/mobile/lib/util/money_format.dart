import 'package:intl/intl.dart';

final NumberFormat _digits = NumberFormat.decimalPatternDigits(
  locale: 'pl_PL',
  decimalDigits: 2,
);

const _nbsp = ' ';
const _minus = '−';

const hiddenAmount = '••••${_nbsp}zł';

bool amountsHidden = false;

String _number(int minor) {
  final text = _digits.format(minor.abs() / 100);
  return minor.abs() < 1000000
      ? text.replaceAll(RegExp(r'\s'), '')
      : text.replaceAll(RegExp(r'\s'), _nbsp);
}

String formatExact(int minor) =>
    '${minor < 0 ? _minus : ''}${_number(minor)}${_nbsp}zł';

String formatExactShort(int minor) =>
    formatExact(minor).replaceFirst(',00$_nbsp', _nbsp);

/// An amount in grosze, as the API sends it, e.g. `1 234,56 zł`.
String formatMinor(int minor) =>
    amountsHidden ? hiddenAmount : formatExact(minor);

String formatShort(int minor) =>
    amountsHidden ? hiddenAmount : formatExactShort(minor);

String formatBare(int minor) =>
    formatShort(minor).replaceFirst('${_nbsp}zł', '');

String formatIn(int minor) => '+${formatMinor(minor)}';

String formatOut(int minor) => '$_minus${formatMinor(minor)}';

({String whole, String rest}) splitAmount(int minor) {
  if (amountsHidden) return (whole: '••••', rest: '${_nbsp}zł');
  final text = formatExact(minor);
  final comma = text.indexOf(',');
  return (whole: text.substring(0, comma), rest: text.substring(comma));
}

String _plural(int n, String one, String few, String many) {
  if (n == 1) return one;
  final tens = n % 100;
  final units = n % 10;
  return units >= 2 && units <= 4 && (tens < 12 || tens > 14) ? few : many;
}

String spokenExact(int minor) {
  final zloty = minor.abs() ~/ 100;
  final grosze = minor.abs() % 100;
  return [
    if (minor < 0) 'minus',
    if (zloty > 0 || grosze == 0)
      '$zloty ${_plural(zloty, 'złoty', 'złote', 'złotych')}',
    if (grosze > 0) '$grosze ${_plural(grosze, 'grosz', 'grosze', 'groszy')}',
  ].join(' ');
}

String spokenMinor(int minor) =>
    amountsHidden ? 'kwota ukryta' : spokenExact(minor);
