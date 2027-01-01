import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../util/haptics.dart';
import '../../util/money_steps.dart';
import '../../widgets/backdrop.dart';
import '../../widgets/pressable.dart';
import '../../widgets/sky_widgets.dart';

/// Full-screen unlock gate shown on launch and resume when a PIN is set.
class LockScreen extends StatefulWidget {
  const LockScreen({
    super.key,
    required this.auth,
    required this.onUnlocked,
    required this.onForgotten,
    this.onBiometricStart,
    this.onBiometricEnd,
  });

  final AuthService auth;
  final VoidCallback onUnlocked;
  final Future<void> Function() onForgotten;

  /// Called around a biometric prompt so the host can ignore the
  /// pause/resume it triggers (which would otherwise re-lock the app).
  final VoidCallback? onBiometricStart;
  final VoidCallback? onBiometricEnd;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = '';
  int? _length;
  bool _error = false;
  bool _checking = false;

  /// Only true when the user has actually turned biometric unlock ON in
  /// Settings (and the device supports it). Never offer it otherwise.
  bool _biometricOffered = false;

  @override
  void initState() {
    super.initState();
    // Run after the first frame so the native window is shown and focused —
    // otherwise the OS (e.g. Windows Hello) won't display its prompt.
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeStartBiometric());
    widget.auth.storedPinLength().then((length) {
      if (mounted) setState(() => _length = length);
    });
  }

  void _press(String digit) {
    if (_checking || _pin.length >= 12) return;
    Haptics.key();
    setState(() {
      _pin += digit;
      _error = false;
    });
    if (_pin.length == _length) _submit();
  }

  void _backspace() {
    if (_checking || _pin.isEmpty) return;
    Haptics.key();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final typed = event.character;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _backspace();
    } else if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _submit();
    } else if (typed != null && RegExp(r'^\d$').hasMatch(typed)) {
      _press(typed);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Future<void> _maybeStartBiometric() async {
    final enabled = await widget.auth.isBiometricEnabled();
    final available = enabled && await widget.auth.canUseBiometrics();
    if (!mounted) return;
    setState(() => _biometricOffered = available);
    if (available) _authenticateBiometric();
  }

  Future<void> _authenticateBiometric() async {
    final l10n = AppLocalizations.of(context);
    widget.onBiometricStart?.call();
    final ok = await widget.auth.authenticateBiometric(l10n.biometricReason);
    widget.onBiometricEnd?.call();
    if (ok && mounted) widget.onUnlocked();
  }

  Future<void> _submit() async {
    if (_checking || _pin.isEmpty) return;
    setState(() => _checking = true);
    final ok = await widget.auth.verifyPin(_pin);
    if (!mounted) return;
    if (ok) {
      widget.onUnlocked();
      return;
    }
    Haptics.error();
    setState(() {
      _checking = false;
      _error = true;
      _pin = '';
    });
  }

  Future<void> _forgot() async {
    final l10n = AppLocalizations.of(context);
    final sure = await confirmDanger(
      context,
      title: l10n.forgotPinTitle,
      body: l10n.forgotPinBody,
      action: l10n.forgotPinAction,
    );
    if (!sure || !mounted) return;
    await attemptMoney(context, widget.onForgotten);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    final low = size.height < 800;
    final keySize = low ? 60.0 : 72.0;
    final gap = low ? 12.0 : 16.0;
    final shown = _pin.length > AuthService.pinLength
        ? _pin.length
        : AuthService.pinLength;

    Widget row(List<Widget> keys) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, key) in keys.indexed) ...[
          if (i > 0) const SizedBox(width: 24),
          key,
        ],
      ],
    );
    Widget digit(String value) => _PinKey(
      key: Key('pin-$value'),
      size: keySize,
      label: value,
      onTap: () => _press(value),
      child: Text(
        value,
        textScaler: TextScaler.noScaling,
        style: AppType.key.copyWith(color: SkyColors.text),
      ),
    );

    return Scaffold(
      backgroundColor: Brand.night,
      body: SkyBackground(
        child: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.height),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    SizedBox(height: padding.top + (low ? 24 : 40)),
                    if (!low) ...[
                      const AppLogo(size: 64),
                      const SizedBox(height: 16),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.unlockTitle,
                        style: AppType.title2.copyWith(color: SkyColors.text),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      label: l10n.pinDigits(_pin.length),
                      liveRegion: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < shown; i++) ...[
                            if (i > 0) const SizedBox(width: 16),
                            _PinDot(full: i < _pin.length),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 32),
                      child: _error
                          ? SkyNotice(l10n.wrongPin, centered: true)
                          : null,
                    ),
                    const SizedBox(height: 8),
                    for (final digits in const [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                    ]) ...[
                      row([for (final d in digits) digit(d)]),
                      SizedBox(height: gap),
                    ],
                    row([
                      _biometricOffered
                          ? _PinKey(
                              size: keySize,
                              label: l10n.useBiometrics,
                              plain: true,
                              onTap: _authenticateBiometric,
                              child: const Icon(
                                AppIcons.fingerprint,
                                size: 32,
                                color: SkyColors.text,
                              ),
                            )
                          : SizedBox.square(dimension: keySize),
                      digit('0'),
                      _PinKey(
                        size: keySize,
                        label: l10n.keyBackspace,
                        plain: true,
                        onTap: _backspace,
                        child: const Icon(
                          AppIcons.backspace,
                          color: SkyColors.text,
                        ),
                      ),
                    ]),
                    if (_length != AuthService.pinLength &&
                        _pin.length >= AuthService.pinLength) ...[
                      const SizedBox(height: 16),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: skyMargin(context),
                        ),
                        child: SkyButton(
                          label: l10n.unlock,
                          busy: _checking,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                    const Spacer(),
                    SkyLink(label: l10n.forgotPin, dark: true, onTap: _forgot),
                    SizedBox(height: padding.bottom + 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinDot extends StatelessWidget {
  const _PinDot({required this.full});

  final bool full;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: AppMotion.of(context, AppMotion.d100),
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: full ? SkyColors.text : Colors.transparent,
      border: Border.all(
        width: 1.5,
        color: full ? SkyColors.text : const Color(0x99FFFFFF),
      ),
    ),
  );
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    super.key,
    required this.size,
    required this.label,
    required this.onTap,
    required this.child,
    this.plain = false,
  });

  final double size;
  final String label;
  final VoidCallback onTap;
  final Widget child;
  final bool plain;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    onSky: true,
    scale: 0.94,
    color: plain ? Colors.transparent : SkyColors.glassFill,
    contentColor: SkyColors.text,
    pressedOpacity: 0.24,
    semanticLabel: label,
    shape: CircleBorder(
      side: plain
          ? BorderSide.none
          : const BorderSide(color: Color(0x99FFFFFF)),
    ),
    child: SizedBox.square(
      dimension: size,
      child: Center(child: child),
    ),
  );
}
