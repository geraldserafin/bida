import '../l10n/app_localizations.dart';

/// A user-typed amount, with a comma or a dot as the decimal separator.
/// Null when it is not a number.
double? parseAmount(String text) {
  final normalized = text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (!RegExp(r'^(\d+(\.\d{0,2})?|\.\d{1,2})$').hasMatch(normalized)) {
    return null;
  }
  return double.parse('0$normalized${normalized.endsWith('.') ? '0' : ''}');
}

int? parseMinor(String text) {
  final value = parseAmount(text);
  return value == null ? null : (value * 100).round();
}

String? amountProblem(AppLocalizations l10n, String text) {
  if (text.trim().isEmpty) return l10n.enterAmount;
  final minor = parseMinor(text);
  if (minor == null) return l10n.amountInvalid;
  return minor > 0 ? null : l10n.enterAmount;
}

/// An amount as it is edited: no trailing `.0`, a comma for the decimals.
String amountText(double value) {
  final text = value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString();
  return text.replaceAll('.', ',');
}
