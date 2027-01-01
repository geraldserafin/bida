import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../state/auth_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/backdrop.dart';
import 'lock_screen.dart';

/// Wraps the app and enforces the PIN lock on launch and whenever the app is
/// resumed from the background.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  final AuthService _auth = AuthService();

  bool _initializing = true;
  bool _hasPin = false;
  bool _locked = false;

  /// While a biometric prompt is up the OS backgrounds us; ignore the
  /// resulting lifecycle events so we don't immediately re-lock.
  bool _authInProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _init() async {
    final hasPin = await _auth.hasPin();
    if (!mounted) return;
    setState(() {
      _hasPin = hasPin;
      _locked = hasPin;
      _initializing = false;
    });
  }

  /// True once the app has been genuinely backgrounded (minimized/hidden), so
  /// we don't re-lock on a mere focus change (alt-tab) on desktop.
  bool _wasBackgrounded = false;

  bool _veiled = false;

  static bool get _hasAppSwitcher =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_hasAppSwitcher) {
      setState(() => _veiled = state != AppLifecycleState.resumed);
    }
    if (_authInProgress) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _wasBackgrounded = true;
    } else if (state == AppLifecycleState.resumed) {
      final wasBackgrounded = _wasBackgrounded;
      _wasBackgrounded = false;
      // Re-check on resume: a PIN may have been set/cleared in Settings.
      _auth.hasPin().then((hasPin) {
        if (!mounted) return;
        setState(() {
          _hasPin = hasPin;
          if (hasPin && wasBackgrounded) _locked = true;
        });
      });
    }
  }

  Future<void> _signOutAndForget() async {
    await context.read<AuthState>().signOut();
    await _auth.clearPin();
    if (!mounted) return;
    setState(() {
      _hasPin = false;
      _locked = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_initializing) {
      return const ColoredBox(color: Brand.night);
    }
    final locked = _hasPin && _locked;
    // The app stays built under the lock screen, so whatever was on screen
    // (e.g. a half-done sign-in) is still there once unlocked.
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: locked,
          child: TickerMode(
            enabled: !locked,
            child: ExcludeFocus(excluding: locked, child: widget.child),
          ),
        ),
        if (locked)
          HeroControllerScope.none(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute(
                builder: (_) => LockScreen(
                  auth: _auth,
                  onUnlocked: () => setState(() => _locked = false),
                  onForgotten: _signOutAndForget,
                  onBiometricStart: () => _authInProgress = true,
                  onBiometricEnd: () => _authInProgress = false,
                ),
              ),
            ),
          ),
        if (_veiled) const SkyBackground(child: Center(child: AppLogo())),
      ],
    );
  }
}
