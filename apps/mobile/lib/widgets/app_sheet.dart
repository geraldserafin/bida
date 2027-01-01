import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../util/haptics.dart';
import 'app_button.dart';
import 'labeled_field.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  builder: (_) => SheetFrame(
    title: title,
    child: Builder(builder: builder),
  ),
);

class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 36,
                height: 5,
                decoration: ShapeDecoration(
                  color: c.borderStrong,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 3, 8, 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: AppType.title2.copyWith(color: c.text),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      icon: const Icon(AppIcons.close),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SheetOption<T> {
  const SheetOption(
    this.value,
    this.label, {
    this.leading,
    this.subtitle,
    this.danger = false,
  });

  final T value;
  final String label;
  final Widget? leading;
  final String? subtitle;
  final bool danger;
}

Future<T?> chooseFromSheet<T>(
  BuildContext context, {
  required String title,
  required List<SheetOption<T>> options,
  T? selected,
}) => showAppSheet<T>(
  context,
  title: title,
  builder: (context) {
    final c = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in options)
          Semantics(
            selected: selected != null && o.value == selected,
            button: true,
            child: Material(
              color: selected != null && o.value == selected
                  ? c.text.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.m),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.m),
                onTap: () {
                  Haptics.select();
                  Navigator.of(context).pop(o.value);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        if (o.leading != null) ...[
                          o.leading!,
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                o.label,
                                style: AppType.body1.copyWith(
                                  color: o.danger ? c.danger : c.text,
                                ),
                              ),
                              if (o.subtitle != null)
                                Text(
                                  o.subtitle!,
                                  style: AppType.caption.copyWith(
                                    color: c.textSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (selected != null && o.value == selected)
                          Icon(AppIcons.check, color: c.primary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  },
);

Future<String?> askText(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String initial = '',
  String? hint,
  String? helper,
  int? maxLength,
  TextInputType? keyboardType,
  String? Function(String text)? problem,
}) => showAppSheet<String>(
  context,
  title: title,
  builder: (_) => _TextForm(
    label: label,
    action: action,
    initial: initial,
    hint: hint,
    helper: helper,
    maxLength: maxLength,
    keyboardType: keyboardType,
    problem: problem,
  ),
);

class _TextForm extends StatefulWidget {
  const _TextForm({
    required this.label,
    required this.action,
    required this.initial,
    required this.hint,
    required this.helper,
    required this.maxLength,
    required this.keyboardType,
    required this.problem,
  });

  final String label;
  final String action;
  final String initial;
  final String? hint;
  final String? helper;
  final int? maxLength;
  final TextInputType? keyboardType;
  final String? Function(String text)? problem;

  @override
  State<_TextForm> createState() => _TextFormState();
}

class _TextFormState extends State<_TextForm> {
  late final _controller = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    final error = widget.problem?.call(text);
    if (error != null) {
      Haptics.error();
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LabeledField(
        label: widget.label,
        controller: _controller,
        autofocus: true,
        hint: widget.hint,
        helper: widget.helper,
        maxLength: widget.maxLength,
        keyboardType: widget.keyboardType,
        errorText: _error,
        onSheet: true,
        onChanged: (text) {
          if (_error == null) return;
          setState(() => _error = widget.problem?.call(text.trim()));
        },
        onSubmitted: (_) => _submit(),
      ),
      const SizedBox(height: 24),
      AppButton(label: widget.action, raised: true, onPressed: _submit),
    ],
  );
}

class SheetMenuButton<T> extends StatelessWidget {
  const SheetMenuButton({
    super.key,
    required this.title,
    required this.options,
    required this.onSelected,
  });

  final String title;
  final List<SheetOption<T>> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context).moreActions,
    icon: const Icon(AppIcons.moreHoriz),
    onPressed: () async {
      final chosen = await chooseFromSheet<T>(
        context,
        title: title,
        options: options,
      );
      if (chosen != null) onSelected(chosen);
    },
  );
}
