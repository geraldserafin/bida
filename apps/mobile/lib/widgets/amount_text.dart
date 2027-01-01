import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../util/money_format.dart';

double shrinkAmount(double size, String whole) {
  final digits = whole.length;
  if (digits <= 6) return size;
  if (digits <= 8) return size * 48 / 56;
  return size * 40 / 56;
}

class AmountText extends StatelessWidget {
  const AmountText(
    this.minor, {
    super.key,
    this.style = AppType.amount1,
    this.color,
    this.textAlign,
    this.short = false,
  });

  final int minor;
  final TextStyle style;
  final Color? color;
  final TextAlign? textAlign;
  final bool short;

  @override
  Widget build(BuildContext context) => Text(
    short ? formatShort(minor) : formatMinor(minor),
    semanticsLabel: spokenMinor(minor),
    textAlign: textAlign,
    style: style.copyWith(color: color ?? AppColors.of(context).text),
  );
}

class HeroAmount extends StatelessWidget {
  const HeroAmount(this.minor, {super.key, this.color});

  final int minor;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (:whole, :rest) = splitAmount(minor);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: whole,
                style: AppType.amountHero.copyWith(
                  fontSize: shrinkAmount(40, whole),
                  color: color ?? c.text,
                ),
              ),
              TextSpan(
                text: rest,
                style: AppType.amountHeroMinor.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          maxLines: 1,
          semanticsLabel: spokenMinor(minor),
        ),
      ),
    );
  }
}
