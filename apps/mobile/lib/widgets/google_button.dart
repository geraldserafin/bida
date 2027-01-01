import 'package:flutter/material.dart';

import 'pressable.dart';

/// "Sign in with Google", drawn the way Google's branding guidelines ask:
/// the standard-colour "G" on its own white area, the dark colours and the
/// logo with its padding.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.label, required this.onPressed});

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;

  static const _fill = Color(0xFF131314);
  static const _stroke = Color(0xFF8E918F);
  static const _text = Color(0xFFE3E3E3);

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed != null ? 1 : 0.5,
    child: Pressable(
      onTap: onPressed,
      onSky: true,
      color: _fill,
      contentColor: Colors.white,
      shape: const StadiumBorder(side: BorderSide(color: _stroke)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // the logo needs a white area to stand on in the dark theme
              Container(
                width: 28,
                height: 28,
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/google/google_g.png',
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 14),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'GoogleSans',
                    color: _text,
                    fontSize: 20,
                    height: 28 / 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
