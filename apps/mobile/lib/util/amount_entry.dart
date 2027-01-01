import 'package:flutter/foundation.dart';

import 'amounts.dart';

enum EntryProblem { tooLong, tooMuch, unreadable }

class AmountEntry extends ChangeNotifier {
  AmountEntry([int? minor]) {
    if (minor != null && minor > 0) {
      _text = amountText(minor / 100);
      _replace = true;
    }
  }

  static const maxMinor = 999999999;

  String _text = '';
  bool _replace = false;
  EntryProblem? _problem;
  int _rejections = 0;

  String get text => _text;
  bool get isEmpty => _text.isEmpty;
  bool get hasComma => _text.contains(',');
  EntryProblem? get problem => _problem;
  int get rejections => _rejections;
  int get minor => parseMinor(_text) ?? 0;

  bool _reject(EntryProblem problem) {
    _problem = problem;
    _rejections++;
    notifyListeners();
    return false;
  }

  bool _accept(String text) {
    _text = text;
    _replace = false;
    _problem = null;
    notifyListeners();
    return true;
  }

  bool press(String key) {
    final base = _replace ? '' : _text;
    if (key == ',') {
      if (base.contains(',')) return false;
      return _accept(base.isEmpty ? '0,' : '$base,');
    }
    if (base == '0') return _accept(key);
    final comma = base.indexOf(',');
    if (comma >= 0 && base.length - comma > 2) {
      return _reject(EntryProblem.tooLong);
    }
    final next = base + key;
    if ((parseMinor(next) ?? 0) > maxMinor) {
      return _reject(EntryProblem.tooMuch);
    }
    return _accept(next);
  }

  void backspace() {
    if (_text.isEmpty) return;
    final shorter = _text.substring(0, _text.length - 1);
    _accept(shorter == '0' ? '' : shorter);
  }

  void clear() => _accept('');

  bool paste(String raw) {
    var text = raw.replaceAll(RegExp(r'zł|PLN|\s', caseSensitive: false), '');
    if (RegExp(r'^\d{1,3}(,\d{3})+\.\d{1,2}$').hasMatch(text)) {
      text = text.replaceAll(',', '');
    }
    final minor = parseMinor(text);
    if (minor == null || minor <= 0) return _reject(EntryProblem.unreadable);
    if (minor > maxMinor) return _reject(EntryProblem.tooMuch);
    return _accept(amountText(minor / 100));
  }
}
