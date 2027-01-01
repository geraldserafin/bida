import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/theme/app_theme.dart';
import 'package:money_planner/widgets/app_button.dart';
import 'package:money_planner/widgets/sky_widgets.dart';

void main() {
  var taps = 0;
  setUp(() => taps = 0);

  Future<void> show(WidgetTester tester, Widget button) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.night,
      home: Scaffold(body: Center(child: button)),
    ),
  );

  final buttons = {
    'on the night': AppButton(label: 'Dalej', onPressed: () => taps++),
    'on the sky': SkyButton(label: 'Dalej', onPressed: () => taps++),
    'of glass': SkyButton(label: 'Dalej', glass: true, onPressed: () => taps++),
  };

  for (final MapEntry(key: where, value: button) in buttons.entries) {
    testWidgets('a button $where survives the frames of a press', (
      tester,
    ) async {
      await show(tester, button);
      final press = await tester.startGesture(
        tester.getCenter(find.text('Dalej')),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 150));
      await press.up();
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('a button $where works from the keyboard', (tester) async {
      await show(tester, button);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  }
}
