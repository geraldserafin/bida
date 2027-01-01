import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../util/haptics.dart';
import 'pressable.dart';

class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.color,
    required this.icon,
    this.size = 40,
    this.selected = false,
  });

  final Color color;
  final IconData icon;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.d150),
      curve: AppMotion.standard,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? color : color.withValues(alpha: 0.16),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size / 2, color: selected ? Brand.night : color),
    ),
  );
}

class CategoryChoice extends StatelessWidget {
  const CategoryChoice({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  static double widthOf(BuildContext context) =>
      80 * (MediaQuery.textScalerOf(context).scale(10) / 10).clamp(1.0, 2.0);

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      width: widthOf(context),
      child: Pressable(
        selected: selected,
        scale: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        onTap: onTap == null
            ? null
            : () {
                Haptics.select();
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? color : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: CategoryTile(
                  color: color,
                  icon: icon,
                  size: 48,
                  selected: selected,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: selected
                    ? AppType.label3.copyWith(color: c.text)
                    : AppType.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = CategoryChoice.widthOf(context);
      final columns = (box.maxWidth / width).floor().clamp(1, 6);
      final free = box.maxWidth - columns * width;
      return Wrap(
        spacing: columns > 1 ? (free / (columns - 1)).floorToDouble() : 0,
        runSpacing: 16,
        children: children,
      );
    },
  );
}
