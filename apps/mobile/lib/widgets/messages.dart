import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

void showMessage(
  ScaffoldMessengerState messenger,
  String text, {
  String? action,
  VoidCallback? onAction,
  bool warning = false,
}) {
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: Duration(seconds: action == null ? 4 : 6),
        persist: false,
        content: Row(
          children: [
            if (warning) ...[
              const Icon(
                AppIcons.warning,
                size: 20,
                fill: 1,
                color: Color(0xFF8A5A00),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(text)),
          ],
        ),
        action: action == null
            ? null
            : SnackBarAction(label: action, onPressed: onAction ?? () {}),
      ),
    );
}

enum NoticeTone { danger, warning, info }

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.tone,
    required this.title,
    this.body,
    this.actions = const [],
  });

  final NoticeTone tone;
  final String title;
  final String? body;
  final List<(String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final (fill, color, content, icon) = switch (tone) {
      NoticeTone.danger => (
        c.dangerContainer,
        c.danger,
        c.onDangerContainer,
        AppIcons.error,
      ),
      NoticeTone.warning => (
        c.warningContainer,
        c.warning,
        c.onWarningContainer,
        AppIcons.warning,
      ),
      NoticeTone.info => (
        c.infoContainer,
        c.info,
        c.onInfoContainer,
        AppIcons.info,
      ),
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.l),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 20, fill: 1, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppType.body1Strong.copyWith(color: content),
                  ),
                  if (body != null) ...[
                    const SizedBox(height: 4),
                    Text(body!, style: AppType.body2.copyWith(color: content)),
                  ],
                  if (actions.isNotEmpty)
                    Transform.translate(
                      offset: const Offset(-12, 0),
                      child: Wrap(
                        children: [
                          for (final (label, onTap) in actions)
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: content,
                                minimumSize: const Size(48, 48),
                              ),
                              onPressed: onTap,
                              child: Text(label),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.warning = false});

  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: warning ? c.warningContainer : c.surface3,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(
        label,
        style: AppType.label3.copyWith(
          color: warning ? c.onWarningContainer : c.textSecondary,
        ),
      ),
    );
  }
}
