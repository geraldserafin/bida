import 'package:flutter/services.dart';

abstract final class Haptics {
  static bool enabled = true;

  static void _run(Future<void> Function() effect) {
    if (enabled) effect();
  }

  static void select() => _run(HapticFeedback.selectionClick);
  static void key() => _run(HapticFeedback.lightImpact);
  static void light() => _run(HapticFeedback.lightImpact);
  static void medium() => _run(HapticFeedback.mediumImpact);
  static void success() => _run(HapticFeedback.successNotification);
  static void warning() => _run(HapticFeedback.warningNotification);
  static void error() => _run(HapticFeedback.errorNotification);
}
