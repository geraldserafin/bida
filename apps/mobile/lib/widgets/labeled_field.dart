import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// A text field with its label above it ("Pole tekstowe" in the design).
class LabeledField extends StatefulWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.enabled = true,
    this.obscure = false,
    this.onSheet = false,
    this.suffixText,
    this.fieldKey,
    this.inputFormatters,
    this.textInputAction,
    this.maxLength,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final bool enabled;
  final bool obscure;
  final bool onSheet;
  final String? suffixText;
  final Key? fieldKey;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final int? maxLength;
  final String? errorText;

  @override
  State<LabeledField> createState() => _LabeledFieldState();
}

class _LabeledFieldState extends State<LabeledField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_changed);
    widget.controller.addListener(_changed);
  }

  @override
  void didUpdateWidget(LabeledField old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    old.controller.removeListener(_changed);
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final error = widget.errorText;
    final clearable =
        _focus.hasFocus &&
        widget.enabled &&
        !widget.obscure &&
        widget.suffixText == null &&
        widget.controller.text.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FieldLabel(
          widget.label,
          color: !widget.enabled
              ? c.textDisabled
              : error != null
              ? c.danger
              : _focus.hasFocus
              ? c.primary
              : null,
        ),
        const SizedBox(height: 8),
        Semantics(
          label: widget.label,
          child: TextField(
            key: widget.fieldKey,
            controller: widget.controller,
            focusNode: _focus,
            keyboardType: widget.keyboardType,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            autofocus: widget.autofocus,
            enabled: widget.enabled,
            obscureText: widget.obscure,
            inputFormatters: widget.inputFormatters,
            textInputAction: widget.textInputAction,
            maxLength: widget.maxLength,
            textCapitalization: widget.keyboardType == null
                ? TextCapitalization.sentences
                : TextCapitalization.none,
            cursorWidth: 2,
            style: AppType.body1.copyWith(
              color: widget.enabled ? c.text : c.textDisabled,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              helperText: widget.helper,
              counterText: '',
              fillColor: !widget.enabled
                  ? Colors.transparent
                  : widget.onSheet
                  ? c.surface3
                  : c.surface2,
              error: error == null ? null : FieldError(error),
              suffixIconConstraints: widget.suffixText == null
                  ? null
                  : const BoxConstraints(),
              suffixIcon: widget.suffixText != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8, right: 16),
                      child: Text(
                        widget.suffixText!,
                        style: AppType.body1.copyWith(color: c.textSecondary),
                      ),
                    )
                  : clearable
                  ? IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).clearButtonTooltip,
                      icon: Icon(
                        AppIcons.cancel,
                        size: 20,
                        fill: 1,
                        color: c.textTertiary,
                      ),
                      onPressed: () {
                        widget.controller.clear();
                        widget.onChanged?.call('');
                      },
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// The small bold label above a field or a group of chips ("Etykieta").
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppType.body1.copyWith(
      color: color ?? AppColors.of(context).textSecondary,
    ),
  );
}

class FieldError extends StatelessWidget {
  const FieldError(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.of(context).danger;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(AppIcons.error, size: 16, fill: 1, color: color),
            const SizedBox(width: 4),
            Expanded(
              child: Text(text, style: AppType.caption.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.link,
    this.onLink,
    this.count,
    this.icon,
    this.iconColor,
  });

  final String title;
  final String? link;
  final VoidCallback? onLink;
  final int? count;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, fill: 1, color: iconColor),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Text.rich(
                  TextSpan(
                    text: title,
                    children: [
                      if (count != null)
                        TextSpan(
                          text: ' ($count)',
                          style: TextStyle(color: c.textSecondary),
                        ),
                    ],
                  ),
                  style: AppType.title3.copyWith(color: c.text),
                ),
              ),
            ),
            if (link != null)
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.only(left: 12),
                ),
                onPressed: onLink,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(link!),
                    const SizedBox(width: 4),
                    const Icon(AppIcons.chevronRight, size: 20),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A label on the left and a value on the right, e.g. "Data   Dziś, 25.11".
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.strong = false,
    this.spokenValue,
  });

  final String label;
  final String value;
  final Color? valueColor;

  /// Both texts bold, for a total.
  final bool strong;
  final String? spokenValue;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final name = Text(
      label,
      style: (strong ? AppType.body1Strong : AppType.body2).copyWith(
        color: strong ? c.text : c.textSecondary,
      ),
    );
    final amount = Text(
      value,
      semanticsLabel: spokenValue,
      style: (strong ? AppType.amount1 : AppType.amount2).copyWith(
        color: valueColor ?? c.text,
      ),
    );
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: largeText(context)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [name, amount],
              )
            : Row(
                children: [
                  Expanded(child: name),
                  const SizedBox(width: 12),
                  amount,
                ],
              ),
      ),
    );
  }
}
