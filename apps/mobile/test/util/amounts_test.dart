import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/util/amounts.dart';
import 'package:money_planner/util/money_format.dart';

void main() {
  test('amounts as people type them', () {
    expect(parseMinor('1 300'), 130000);
    expect(parseMinor('1 300,50'), 130050);
    expect(parseMinor('12,'), 1200);
    expect(parseMinor('.5'), 50);
    expect(parseMinor(formatPlain(1234.56)), 123456);
  });

  test('what is not an amount is not a zero', () {
    for (final text in ['', 'abc', '-5', '1.300', '1,2,3', '1e5', ',']) {
      expect(parseMinor(text), isNull, reason: text);
    }
  });
}
