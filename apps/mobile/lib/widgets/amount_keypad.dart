import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../util/amount_entry.dart';
import '../util/haptics.dart';
import '../util/money_format.dart';
import 'amount_text.dart';
import 'pressable.dart';

class AmountDisplay extends StatefulWidget {
  const AmountDisplay({super.key, required this.entry, this.hero = false});

  final AmountEntry entry;
  final bool hero;

  @override
  State<AmountDisplay> createState() => _AmountDisplayState();
}

class _AmountDisplayState extends State<AmountDisplay>
    with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(
    vsync: this,
    duration: AppMotion.d300,
  );
  static final _shakeX = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -6), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -6, end: 6), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 6, end: -4), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -4, end: 4), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 4, end: 0), weight: 1),
  ]);
  late int _seen = widget.entry.rejections;

  @override
  void initState() {
    super.initState();
    widget.entry.addListener(_changed);
  }

  @override
  void dispose() {
    widget.entry.removeListener(_changed);
    _shake.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    if (widget.entry.rejections == _seen) return;
    _seen = widget.entry.rejections;
    Haptics.error();
    if (!AppMotion.reduced(context)) _shake.forward(from: 0);
  }

  Future<void> _menu(Offset at) async {
    final l10n = MaterialLocalizations.of(context);
    Haptics.medium();
    final chosen = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(at.dx, at.dy, at.dx, at.dy),
      items: [
        PopupMenuItem(value: 'paste', child: Text(l10n.pasteButtonLabel)),
        PopupMenuItem(value: 'copy', child: Text(l10n.copyButtonLabel)),
      ],
    );
    if (chosen == 'paste') {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      widget.entry.paste(data?.text ?? '');
    } else if (chosen == 'copy') {
      await Clipboard.setData(ClipboardData(text: widget.entry.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final entry = widget.entry;
    final comma = entry.text.indexOf(',');
    final digits = comma < 0 ? entry.text : entry.text.substring(0, comma);
    final whole = digits.isEmpty ? '0' : _grouped(digits);
    final rest = comma < 0 ? '' : entry.text.substring(comma);
    final big = widget.hero ? AppType.amountHero : AppType.amountDisplay;
    final small = widget.hero
        ? AppType.amountHeroMinor
        : AppType.amountDisplayMinor;
    final size = shrinkAmount(big.fontSize!, whole);
    final problem = switch (entry.problem) {
      EntryProblem.tooMuch => l10n.amountTooMuch,
      EntryProblem.unreadable => l10n.amountUnreadable,
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l10n.amount,
          value: spokenExact(entry.minor),
          liveRegion: true,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPressStart: (d) => _menu(d.globalPosition),
            child: AnimatedBuilder(
              animation: _shake,
              builder: (context, child) => Transform.translate(
                offset: Offset(_shakeX.evaluate(_shake), 0),
                child: child,
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        whole,
                        style: big.copyWith(
                          fontSize: size,
                          color: entry.isEmpty ? c.textTertiary : c.text,
                        ),
                      ),
                      if (rest.isNotEmpty)
                        Text(
                          rest,
                          style: small.copyWith(color: c.textSecondary),
                        ),
                      _Cursor(
                        style: big.copyWith(fontSize: size),
                        height: size * 48 / 56,
                      ),
                      Text(
                        ' zł',
                        style: small.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (problem != null)
          Semantics(
            liveRegion: true,
            child: Text(
              problem,
              textAlign: TextAlign.center,
              style: AppType.caption.copyWith(color: c.danger),
            ),
          ),
      ],
    );
  }

  static String _grouped(String digits) {
    if (digits.length < 5) return digits;
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(' ');
      out.write(digits[i]);
    }
    return out.toString();
  }
}

class _Cursor extends StatelessWidget {
  const _Cursor({required this.style, required this.height});

  final TextStyle style;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 7,
    child: Stack(
      alignment: Alignment.centerRight,
      children: [
        Text('', style: style),
        Container(
          width: 3,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.of(context).primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    ),
  );
}

class AmountKeypad extends StatelessWidget {
  const AmountKeypad({
    super.key,
    required this.entry,
    this.onSubmit,
    this.onSheet = false,
  });

  final AmountEntry entry;
  final VoidCallback? onSubmit;
  final bool onSheet;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    [',', '0', '<'],
  ];

  void _press(String key) {
    if (key == '<') {
      Haptics.key();
      entry.backspace();
    } else if (entry.press(key)) {
      Haptics.key();
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace ||
        key == LogicalKeyboardKey.delete) {
      _press('<');
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      onSubmit?.call();
      return KeyEventResult.handled;
    }
    final typed = event.character;
    if (typed == ',' || typed == '.') {
      _press(',');
      return KeyEventResult.handled;
    }
    if (typed != null && RegExp(r'^\d$').hasMatch(typed)) {
      _press(typed);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final low = lowScreen(context);
    final height = low
        ? minTouchTarget
        : onSheet || MediaQuery.sizeOf(context).height < 800
        ? 52.0
        : 60.0;
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: ListenableBuilder(
        listenable: entry,
        builder: (context, _) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, row) in _rows.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    for (final (j, key) in row.indexed) ...[
                      if (j > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _Key(
                          value: key,
                          height: height,
                          color: onSheet ? c.surface3 : c.surface,
                          enabled: key != ',' || !entry.hasComma,
                          label: switch (key) {
                            ',' => l10n.keyComma,
                            '<' => l10n.keyBackspace,
                            _ => key,
                          },
                          onTap: () => _press(key),
                          onLongPress: key == '<'
                              ? () {
                                  Haptics.medium();
                                  entry.clear();
                                }
                              : null,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.value,
    required this.height,
    required this.color,
    required this.enabled,
    required this.label,
    required this.onTap,
    required this.onLongPress,
  });

  final String value;
  final double height;
  final Color color;
  final bool enabled;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = enabled ? c.text : c.textDisabled;
    return Pressable(
      key: Key('key-$value'),
      onTap: enabled ? onTap : null,
      onLongPress: onLongPress,
      color: color,
      scale: 0.94,
      pressedOpacity: 0.14,
      semanticLabel: label,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: SizedBox(
        height: height,
        child: Center(
          child: value == '<'
              ? Icon(AppIcons.backspace, color: text)
              : Text(value, style: AppType.key.copyWith(color: text)),
        ),
      ),
    );
  }
}
