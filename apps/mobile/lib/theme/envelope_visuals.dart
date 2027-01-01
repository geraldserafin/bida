import 'package:flutter/material.dart';

import '../models/models.dart';
import 'app_theme.dart';

/// Icon keys a user can choose from, mapped to their [IconData].
///
/// Stored as a string key on [Envelope] so the database stays icon-library
/// agnostic and the choice survives export/import.
const Map<String, IconData> envelopeIcons = <String, IconData>{
  'home': AppIcons.home,
  'bolt': AppIcons.bolt,
  'wifi': AppIcons.wifi,
  'phone': AppIcons.smartphone,
  'build': AppIcons.build,
  'pets': AppIcons.pets,
  'shopping_cart': AppIcons.shoppingCart,
  'basket': AppIcons.shoppingBasket,
  'restaurant': AppIcons.restaurant,
  'coffee': AppIcons.localCafe,
  'directions_car': AppIcons.directionsCar,
  'directions_bus': AppIcons.directionsBus,
  'flight': AppIcons.flight,
  'favorite': AppIcons.favorite,
  'medical': AppIcons.medicalServices,
  'fitness': AppIcons.fitnessCenter,
  'movie': AppIcons.movie,
  'celebration': AppIcons.celebration,
  'games': AppIcons.sportsEsports,
  'ticket': AppIcons.localActivity,
  'checkroom': AppIcons.checkroom,
  'bag': AppIcons.shoppingBag,
  'gift': AppIcons.cardGiftcard,
  'child': AppIcons.childCare,
  'school': AppIcons.school,
  'work': AppIcons.work,
  'savings': AppIcons.savings,
  'wallet': AppIcons.accountBalanceWallet,
  'label': AppIcons.label,
  'category': AppIcons.category,
};

const _oldIcons = {'car': 'directions_car', 'health': 'favorite'};

const List<String> envelopeColorPalette = <String>[
  '#F6AB6B',
  '#DCBA5C',
  '#B4C96D',
  '#83D494',
  '#52D7C1',
  '#47D2E8',
  '#6FC8FF',
  '#A0BAFF',
  '#CAACFF',
  '#E9A1E3',
  '#FD9CBA',
  '#FFA08F',
];

const _oldColors = {
  '#F59E0B': '#DCBA5C',
  '#F97316': '#F6AB6B',
  '#60A5FA': '#A0BAFF',
  '#A78BFA': '#CAACFF',
  '#10B981': '#52D7C1',
  '#F472B6': '#E9A1E3',
  '#22C55E': '#83D494',
  '#EC4899': '#E9A1E3',
  '#6366F1': '#A0BAFF',
  '#14B8A6': '#52D7C1',
  '#EF4444': '#FD9CBA',
  '#A855F7': '#CAACFF',
  '#3B82F6': '#6FC8FF',
  '#EAB308': '#DCBA5C',
  '#8B5CF6': '#CAACFF',
  '#64748B': '#A29DB9',
};

String shownColor(String hex) => _oldColors[hex.toUpperCase()] ?? hex;

String shownIcon(String? key) => _oldIcons[key] ?? key ?? 'label';

Color parseHex(String color) {
  var hex = color.replaceFirst('#', '').trim();
  if (hex.length == 6) hex = 'FF$hex';
  final value = int.tryParse(hex, radix: 16);
  return value == null ? CategoryColors.neutral : Color(value);
}

/// Resolves the string `color`/`icon` stored on a [Envelope] into real Flutter
/// values, with sensible fallbacks so bad data never crashes the UI.
extension EnvelopeVisuals on Envelope {
  Color get displayColor => parseHex(shownColor(color));

  IconData get displayIcon => envelopeIcons[shownIcon(icon)] ?? AppIcons.label;
}
