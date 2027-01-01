import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../util/haptics.dart';
import '../util/money_format.dart';

/// What the households on the dashboard show (F38): the calendar month, the
/// current period of the chosen household, or a range of days.
enum DashboardRange { month, period, custom }

/// User preferences: the last household and what the dashboard shows.
/// Persisted in secure storage (small, device-local, no server).
class AppSettings extends ChangeNotifier {
  static const _kHideAmounts = 'pref_hide_amounts';
  static const _kHaptics = 'pref_haptics';
  static const _kReduceMotion = 'pref_reduce_motion';
  static const _kHousehold = 'pref_household';
  static const _kRange = 'pref_dashboard_range';
  static const _kFrom = 'pref_dashboard_from';
  static const _kTo = 'pref_dashboard_to';

  final FlutterSecureStorage _storage;

  AppSettings({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  bool get hideAmounts => amountsHidden;
  bool get haptics => Haptics.enabled;

  bool _reduceMotion = false;
  bool get reduceMotion => _reduceMotion;

  /// The household chosen last (F06); null before there is one.
  String? _householdId;
  String? get householdId => _householdId;

  DashboardRange _range = DashboardRange.month;
  DashboardRange get dashboardRange => _range;

  DateTime? _from;
  DateTime? _to;

  /// The days of a custom range, both included.
  DateTimeRange? get customRange => _from == null || _to == null
      ? null
      : DateTimeRange(start: _from!, end: _to!);

  Future<void> load() async {
    amountsHidden = await _storage.read(key: _kHideAmounts) == 'true';
    Haptics.enabled = await _storage.read(key: _kHaptics) != 'false';
    _reduceMotion = await _storage.read(key: _kReduceMotion) == 'true';
    _householdId = await _storage.read(key: _kHousehold);
    _range =
        DashboardRange.values.asNameMap()[await _storage.read(key: _kRange)] ??
        DashboardRange.month;
    _from = DateTime.tryParse(await _storage.read(key: _kFrom) ?? '');
    _to = DateTime.tryParse(await _storage.read(key: _kTo) ?? '');
    notifyListeners();
  }

  Future<void> setHideAmounts(bool value) async {
    amountsHidden = value;
    notifyListeners();
    await _storage.write(key: _kHideAmounts, value: '$value');
  }

  Future<void> setHaptics(bool value) async {
    Haptics.enabled = value;
    notifyListeners();
    await _storage.write(key: _kHaptics, value: '$value');
  }

  Future<void> setReduceMotion(bool value) async {
    _reduceMotion = value;
    notifyListeners();
    await _storage.write(key: _kReduceMotion, value: '$value');
  }

  Future<void> setHousehold(String? id) async {
    if (id == _householdId) return;
    _householdId = id;
    notifyListeners();
    if (id == null) {
      await _storage.delete(key: _kHousehold);
    } else {
      await _storage.write(key: _kHousehold, value: id);
    }
  }

  Future<void> setDashboardRange(
    DashboardRange range, {
    DateTimeRange? custom,
  }) async {
    _range = range;
    if (custom != null) {
      _from = custom.start;
      _to = custom.end;
      await _storage.write(key: _kFrom, value: custom.start.toIso8601String());
      await _storage.write(key: _kTo, value: custom.end.toIso8601String());
    }
    notifyListeners();
    await _storage.write(key: _kRange, value: range.name);
  }
}
