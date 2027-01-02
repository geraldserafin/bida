import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/state/app_settings.dart';
import 'package:money_planner/util/haptics.dart';
import 'package:money_planner/util/money_format.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  tearDown(() {
    amountsHidden = false;
    Haptics.enabled = true;
  });

  Future<AppSettings> restart() async {
    final settings = AppSettings();
    await settings.load();
    return settings;
  }

  test('starts with the defaults when nothing was saved', () async {
    final settings = await restart();
    expect(settings.hideAmounts, false);
    expect(settings.haptics, true);
    expect(settings.reduceMotion, false);
    expect(settings.householdId, isNull);
    expect(settings.dashboardRange, DashboardRange.month);
    expect(settings.customRange, isNull);
  });

  test('reads what was saved before', () async {
    FlutterSecureStorage.setMockInitialValues({
      'pref_hide_amounts': 'true',
      'pref_haptics': 'false',
      'pref_reduce_motion': 'true',
      'pref_household': 'h1',
      'pref_dashboard_range': 'period',
    });
    final settings = await restart();
    expect(settings.hideAmounts, true);
    expect(settings.haptics, false);
    expect(settings.reduceMotion, true);
    expect(settings.householdId, 'h1');
    expect(settings.dashboardRange, DashboardRange.period);
  });

  test('an unknown dashboard range falls back to the month', () async {
    FlutterSecureStorage.setMockInitialValues({'pref_dashboard_range': 'year'});
    final settings = await restart();
    expect(settings.dashboardRange, DashboardRange.month);
  });

  test('the choices survive a restart', () async {
    final settings = await restart();
    await settings.setHideAmounts(true);
    await settings.setHaptics(false);
    await settings.setReduceMotion(true);
    await settings.setHousehold('h2');

    amountsHidden = false;
    Haptics.enabled = true;
    final again = await restart();
    expect(again.hideAmounts, true);
    expect(again.haptics, false);
    expect(again.reduceMotion, true);
    expect(again.householdId, 'h2');
  });

  test('hiding amounts hides them in the whole app', () async {
    final settings = await restart();
    await settings.setHideAmounts(true);
    expect(amountsHidden, true);
  });

  test('forgetting the household forgets it after a restart too', () async {
    final settings = await restart();
    await settings.setHousehold('h1');
    await settings.setHousehold(null);
    final again = await restart();
    expect(again.householdId, isNull);
  });

  test('a custom range of days is kept with its days', () async {
    final range = DateTimeRange(
      start: DateTime(2027, 1, 5),
      end: DateTime(2027, 1, 20),
    );
    final settings = await restart();
    await settings.setDashboardRange(DashboardRange.custom, custom: range);

    final again = await restart();
    expect(again.dashboardRange, DashboardRange.custom);
    expect(again.customRange, range);
  });

  test(
    'tells the screens about a change, but not about the same household',
    () async {
      final settings = await restart();
      var notified = 0;
      settings.addListener(() => notified++);

      await settings.setHousehold('h1');
      expect(notified, 1);

      await settings.setHousehold('h1');
      expect(notified, 1);

      await settings.setReduceMotion(true);
      expect(notified, 2);
    },
  );
}
