import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';

class DialogChoice<T> {
  const DialogChoice(
    this.value,
    this.label, {
    this.kind = ButtonKind.tonal,
    this.buttonKey,
  });

  final T value;
  final String label;
  final ButtonKind kind;
  final Key? buttonKey;
}

Future<T?> showAppDialog<T>(
  BuildContext context, {
  required String title,
  String? body,
  Widget? content,
  required List<DialogChoice<T>> choices,
  String? cancelLabel,
  bool cancel = true,
  bool danger = false,
}) => showDialog<T>(
  context: context,
  barrierDismissible: false,
  builder: (_) => AppDialog<T>(
    title: title,
    body: body,
    content: content,
    choices: choices,
    cancelLabel: cancelLabel,
    cancel: cancel,
    danger: danger,
  ),
);

class AppDialog<T> extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.choices,
    this.body,
    this.content,
    this.cancelLabel,
    this.cancel = true,
    this.danger = false,
  });

  final String title;
  final String? body;
  final Widget? content;
  final List<DialogChoice<T>> choices;
  final String? cancelLabel;
  final bool cancel;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shadowColor: Colors.black,
      elevation: 12,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (danger) ...[
                        Icon(AppIcons.error, fill: 1, color: c.danger),
                        const SizedBox(height: 16),
                      ],
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: AppType.title2.copyWith(color: c.text),
                        ),
                      ),
                      if (body != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          body!,
                          style: AppType.body2.copyWith(color: c.textSecondary),
                        ),
                      ],
                      if (content != null) ...[
                        const SizedBox(height: 16),
                        content!,
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              for (final choice in choices) ...[
                AppButton(
                  key: choice.buttonKey,
                  label: choice.label,
                  kind: choice.kind,
                  size: ButtonSize.m,
                  raised: true,
                  onPressed: () => Navigator.of(context).pop(choice.value),
                ),
                const SizedBox(height: 8),
              ],
              if (cancel)
                AppButton(
                  label: cancelLabel ?? AppLocalizations.of(context).cancel,
                  kind: ButtonKind.tonal,
                  size: ButtonSize.m,
                  raised: true,
                  onPressed: () => Navigator.of(context).pop(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
