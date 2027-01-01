import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/util/amount_entry.dart';

AmountEntry typed(String keys) {
  final entry = AmountEntry();
  keys.split('').forEach(entry.press);
  return entry;
}

void main() {
  test('digits and one comma', () {
    expect(typed('45,99').minor, 4599);
    expect(typed(',5').text, '0,5');
    expect(typed('007').text, '7');
    expect(typed('1,,2').text, '1,2');
  });

  test('a third grosz and too much money are refused', () {
    final entry = typed('1,23');
    expect(entry.press('4'), isFalse);
    expect(entry.text, '1,23');
    expect(entry.problem, EntryProblem.tooLong);
    expect(entry.rejections, 1);

    final big = typed('9999999');
    expect(big.press('9'), isFalse);
    expect(big.problem, EntryProblem.tooMuch);
    expect(big.minor, 999999900);
  });

  test('an existing amount is replaced by the first digit', () {
    final entry = AmountEntry(4550);
    expect(entry.text, '45,5');
    entry.press('7');
    expect(entry.text, '7');

    final shorter = AmountEntry(4500)..backspace();
    expect(shorter.text, '4');
  });

  test('deleting ends with nothing typed', () {
    final entry = typed('0,5')
      ..backspace()
      ..backspace();
    expect(entry.isEmpty, isTrue);
    expect((typed('123')..clear()).minor, 0);
  });

  test('amounts pasted from a message', () {
    for (final (text, minor) in const [
      ('45,99', 4599),
      ('45.99', 4599),
      ('1 234,56', 123456),
      ('1,234.56', 123456),
      ('45 zł', 4500),
      ('PLN 45,99', 4599),
    ]) {
      final entry = AmountEntry();
      expect(entry.paste(text), isTrue, reason: text);
      expect(entry.minor, minor, reason: text);
    }
    expect(AmountEntry().paste('cześć'), isFalse);
  });
}
