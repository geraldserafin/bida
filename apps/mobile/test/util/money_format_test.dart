import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/util/money_format.dart';

void main() {
  tearDown(() => amountsHidden = false);

  String plain(String text) => text.replaceAll(' ', ' ');

  test('four digits stay together, more are grouped', () {
    expect(plain(formatMinor(4599)), '45,99 zł');
    expect(plain(formatMinor(123456)), '1234,56 zł');
    expect(plain(formatMinor(1234567)), '12 345,67 zł');
    expect(plain(formatMinor(-4599)), '−45,99 zł');
  });

  test('a plan drops the zero grosze, a list never does', () {
    expect(plain(formatShort(50000)), '500 zł');
    expect(plain(formatShort(50050)), '500,50 zł');
    expect(plain(formatMinor(50000)), '500,00 zł');
  });

  test('hidden amounts do not give away their size', () {
    amountsHidden = true;
    expect(formatMinor(1), formatMinor(99999999));
    expect(plain(formatMinor(1)), '•••• zł');
    expect(spokenMinor(4599), 'kwota ukryta');
    expect(plain(formatExact(4599)), '45,99 zł');
  });

  test('amounts as a screen reader says them', () {
    const spoken = {
      100: '1 złoty',
      200: '2 złote',
      500: '5 złotych',
      1200: '12 złotych',
      1400: '14 złotych',
      2200: '22 złote',
      11200: '112 złotych',
      0: '0 złotych',
      1: '1 grosz',
      3: '3 grosze',
      13: '13 groszy',
      -4599: 'minus 45 złotych 99 groszy',
    };
    spoken.forEach((minor, text) => expect(spokenExact(minor), text));
  });
}
