import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.onAction,
    this.main = false,
    this.error = false,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onAction;
  final bool main;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: error ? c.dangerContainer : c.surface2,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                weight: error ? 400 : 300,
                opticalSize: 40,
                fill: error ? 1 : 0,
                color: error ? c.danger : c.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          MergeSemantics(
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: AppType.title3.copyWith(color: c.text),
                ),
                if (body != null) ...[
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      body!,
                      textAlign: TextAlign.center,
                      style: AppType.body2.copyWith(color: c.textSecondary),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 24),
            AppButton(
              label: action!,
              kind: main ? ButtonKind.primary : ButtonKind.tonal,
              size: ButtonSize.m,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
