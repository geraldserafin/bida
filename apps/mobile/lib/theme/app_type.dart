import 'package:flutter/widgets.dart';

abstract final class AppType {
  static const family = 'JetBrainsMonoNL';
  static const fallback = ['monospace'];

  static const _regular = FontWeight.w400;
  static const _medium = FontWeight.w500;
  static const _bold = FontWeight.w700;

  static const amountDisplay = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 56,
    height: 64 / 56,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const amountDisplayMinor = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const amountHero = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 40,
    height: 52 / 40,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const amountHeroMinor = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const title1 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 30,
    height: 40 / 30,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const title1Light = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 30,
    height: 40 / 30,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const title2 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 22,
    height: 28 / 22,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const title3 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const buttonXl = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 20,
    height: 28 / 20,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const label1 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: _medium,
    letterSpacing: 0,
  );
  static const label2 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const label3 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const body1 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 24 / 15,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const body1Strong = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 24 / 15,
    fontWeight: _medium,
    letterSpacing: 0,
  );
  static const body2 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const caption = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const amount1 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: _bold,
    letterSpacing: 0,
  );
  static const amount2 = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: _regular,
    letterSpacing: 0,
  );
  static const key = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 28,
    height: 32 / 28,
    fontWeight: _medium,
    letterSpacing: 0,
  );
}
