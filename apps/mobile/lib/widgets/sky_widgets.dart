import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'pressable.dart';

class SkyButton extends StatefulWidget {
  const SkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.glass = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool glass;
  final bool busy;

  @override
  State<SkyButton> createState() => _SkyButtonState();
}

class _SkyButtonState extends State<SkyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final solid = !widget.glass || MediaQuery.highContrastOf(context);
    final content = widget.glass ? SkyColors.text : Brand.coral;
    final off = widget.onPressed == null && !widget.busy;
    Widget button = Pressable(
      onTap: widget.busy ? null : widget.onPressed,
      onSky: true,
      color: solid ? Brand.violet : const Color(0x14FFFFFF),
      contentColor: content,
      pressedOpacity: widget.glass ? 0.10 : 0.12,
      onPressedChanged: (v) => setState(() => _pressed = v),
      shadows: solid && !off ? AppShadows.button : null,
      shape: StadiumBorder(
        side: widget.glass
            ? const BorderSide(color: SkyColors.glassBorder)
            : BorderSide.none,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 68,
          minWidth: double.infinity,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Center(
            heightFactor: 1,
            child: widget.busy
                ? SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      strokeCap: StrokeCap.round,
                      color: content,
                    ),
                  )
                : Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: AppType.buttonXl.copyWith(
                      color: content,
                      fontWeight: _pressed ? FontWeight.w700 : null,
                    ),
                  ),
          ),
        ),
      ),
    );
    if (!solid) {
      button = ClipPath(
        clipper: const ShapeBorderClipper(shape: StadiumBorder()),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: button,
        ),
      );
    }
    return Opacity(opacity: off ? 0.5 : 1, child: button);
  }
}

class SkyField extends StatefulWidget {
  const SkyField({
    super.key,
    required this.label,
    required this.controller,
    this.fieldKey,
    this.hint,
    this.enabled = true,
    this.error = false,
    this.autofocus = false,
    this.keyboardType,
    this.autofillHints,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final Key? fieldKey;
  final String? hint;
  final bool enabled;
  final bool error;
  final bool autofocus;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<SkyField> createState() => _SkyFieldState();
}

class _SkyFieldState extends State<SkyField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.m),
      borderSide: BorderSide(color: color, width: width),
    );
    final error = border(SkyColors.error, 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: AppType.body1.copyWith(color: SkyColors.textSecondary),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: widget.label,
          child: TextField(
            key: widget.fieldKey,
            controller: widget.controller,
            focusNode: _focus,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            keyboardType: widget.keyboardType,
            autofillHints: widget.autofillHints,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            cursorColor: SkyColors.text,
            cursorWidth: 2,
            style: AppType.body1.copyWith(
              color: widget.enabled ? SkyColors.text : SkyColors.placeholder,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppType.body1.copyWith(color: SkyColors.placeholder),
              fillColor: MediaQuery.highContrastOf(context)
                  ? Brand.violet
                  : _focus.hasFocus
                  ? SkyColors.glassFocus
                  : SkyColors.glassFill,
              enabledBorder: widget.error
                  ? error
                  : border(SkyColors.glassBorder, 1),
              disabledBorder: border(const Color(0x47FFFFFF), 1),
              focusedBorder: widget.error ? error : border(SkyColors.text, 2),
            ),
          ),
        ),
      ],
    );
  }
}

class CodeField extends StatefulWidget {
  const CodeField({
    super.key,
    required this.label,
    required this.controller,
    this.fieldKey,
    this.enabled = true,
    this.error = false,
    this.onChanged,
    this.onCompleted,
  });

  static const length = 6;

  final String label;
  final TextEditingController controller;
  final Key? fieldKey;
  final bool enabled;
  final bool error;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onCompleted;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _focus = FocusNode();

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    widget.controller.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: AppType.body1.copyWith(color: SkyColors.textSecondary),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 56,
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < CodeField.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _CodeBox(
                          digit: i < code.length ? code[i] : null,
                          active: _focus.hasFocus && i == code.length,
                          error: widget.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned.fill(
                child: Semantics(
                  label: widget.label,
                  child: TextField(
                    key: widget.fieldKey,
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: true,
                    showCursor: false,
                    enableInteractiveSelection: true,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(CodeField.length),
                    ],
                    style: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 1,
                    ),
                    decoration: const InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                    ),
                    onChanged: (value) {
                      widget.onChanged?.call(value);
                      if (value.length == CodeField.length) {
                        widget.onCompleted?.call();
                      }
                    },
                    onSubmitted: (_) => widget.onCompleted?.call(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodeBox extends StatelessWidget {
  const _CodeBox({
    required this.digit,
    required this.active,
    required this.error,
  });

  final String? digit;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: AppMotion.of(context, AppMotion.d100),
    height: 56,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: active ? SkyColors.glassFocus : SkyColors.glassFill,
      borderRadius: BorderRadius.circular(AppRadius.m),
      border: Border.all(
        width: error || active ? 2 : 1,
        color: error
            ? SkyColors.error
            : active
            ? SkyColors.text
            : SkyColors.glassBorder,
      ),
    ),
    child: digit != null
        ? Text(
            digit!,
            textScaler: TextScaler.noScaling,
            style: AppType.key.copyWith(color: SkyColors.text),
          )
        : active
        ? const SizedBox(
            width: 2,
            height: 28,
            child: ColoredBox(color: SkyColors.text),
          )
        : null,
  );
}

class SkyNotice extends StatelessWidget {
  const SkyNotice(
    this.text, {
    super.key,
    this.error = true,
    this.centered = false,
  });

  final String text;
  final bool error;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Align(
        alignment: centered ? Alignment.center : Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: error ? c.dangerContainer : Brand.violet,
            borderRadius: BorderRadius.circular(AppRadius.s),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                error ? AppIcons.error : AppIcons.info,
                size: 16,
                fill: 1,
                color: error ? c.danger : SkyColors.text,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  style: AppType.caption.copyWith(
                    color: error ? c.onDangerContainer : SkyColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SkyLink extends StatelessWidget {
  const SkyLink({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.dark = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = dark
        ? SkyColors.textDark
        : onTap == null
        ? SkyColors.textSecondary
        : SkyColors.text;
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color,
        disabledForegroundColor: color,
        minimumSize: const Size(48, 48),
        padding: EdgeInsets.zero,
      ),
      onPressed: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              style: (dark ? AppType.label3 : AppType.label2).copyWith(
                color: color,
                decoration: onTap == null ? null : TextDecoration.underline,
                decorationColor: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SkySeparator extends StatelessWidget {
  const SkySeparator(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(height: 1, child: ColoredBox(color: Color(0x40FFFFFF))),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: AppType.body2.copyWith(color: SkyColors.textSecondary),
          ),
        ),
        line,
      ],
    );
  }
}

class SkyBack extends StatelessWidget {
  const SkyBack({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    icon: const Icon(AppIcons.chevronLeft, size: 28, color: SkyColors.text),
    onPressed: onPressed,
  );
}

class StepIndicator extends StatelessWidget {
  const StepIndicator({super.key, required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: AnimatedContainer(
                duration: AppMotion.of(context, AppMotion.d250),
                curve: AppMotion.standard,
                height: 4,
                decoration: ShapeDecoration(
                  color: i < step ? c.primary : c.track,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
