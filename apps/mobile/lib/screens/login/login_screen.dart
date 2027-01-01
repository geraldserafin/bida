import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/api_exception.dart';
import '../../data/google_credential.dart';
import '../../data/google_sign_in.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_state.dart';
import '../../theme/app_theme.dart';
import '../../util/api_errors.dart';
import '../../util/haptics.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dialog.dart';
import '../../widgets/backdrop.dart';
import '../../widgets/google_button.dart';
import '../../widgets/sky_screen.dart';
import '../../widgets/sky_widgets.dart';

/// Signing in without a password: the user gets a code (and a link) by e-mail
/// and types the code here, or continues with Google. Either way they first
/// accept how their data is processed.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  static const emailFieldKey = Key('login-email');
  static const codeFieldKey = Key('login-code');
  static const consentKey = Key('login-consent');

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  String? _emailError;
  String? _codeError;
  Timer? _ticker;
  int _wait = 0;

  /// The address a code was sent to; null while the address is being asked.
  String? _sentTo;
  bool _consent = false;
  bool _busy = false;
  bool _resent = false;
  String? _error;

  /// Google sign-ins that came back without signing the user in. After a few
  /// the button is turned off, so nobody keeps trying something that does not
  /// work, and the e-mail code is offered instead.
  int _googleFailures = 0;
  static const _googleAttempts = 3;
  bool get _googleGaveUp => _googleFailures >= _googleAttempts;

  @override
  void initState() {
    super.initState();
    _restorePendingCode();
  }

  /// Back on the code step when a code was sent shortly before: the user went
  /// to their mail for it and Android closed the app meanwhile.
  Future<void> _restorePendingCode() async {
    final email = await context.read<AuthState>().pendingCodeEmail();
    if (email == null || !mounted || _sentTo != null) return;
    setState(() {
      _emailController.text = email;
      _sentTo = email;
      // a code is only sent once the consent is given
      _consent = true;
    });
  }

  void _startWaiting() {
    _ticker?.cancel();
    setState(() => _wait = 60);
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _wait <= 1) timer.cancel();
      if (mounted) setState(() => _wait--);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  /// False, with the reason under the form, until the consent is ticked.
  Future<bool> _ensureConsented() async {
    if (_consent) return true;

    final l10n = AppLocalizations.of(context);
    final accepted = await showAppDialog<bool>(
      context,
      title: l10n.consentTitle,
      body: l10n.consent,
      choices: [
        DialogChoice(
          true,
          l10n.consentAccept,
          kind: ButtonKind.primary,
          buttonKey: LoginScreen.consentKey,
        ),
      ],
    );

    if (!mounted) return false;

    if (accepted == true) {
      setState(() {
        _consent = true;
        if (_error == l10n.consentRequired) _error = null;
      });
      return true;
    }

    setState(() => _error = l10n.consentRequired);
    return false;
  }

  /// Runs [action]; an error of the server becomes the text under the form.
  Future<bool> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _resent = false;
      _error = null;
      _codeError = null;
    });
    try {
      await action();
      return true;
    } on ApiException catch (error) {
      if (!mounted) return false;
      Haptics.error();
      setState(() {
        if (error.tag == 'InvalidLogin') {
          _codeError = l10n.invalidCode;
          _codeController.clear();
        } else {
          _error = error.tag == 'TooManyRequests'
              ? l10n.tooManyCodes
              : apiErrorMessage(l10n, error);
        }
      });
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    // sending again needs no code yet, and the address was checked before
    if (_sentTo == null && !_emailIsFine()) return;
    final auth = context.read<AuthState>();
    if (!await _ensureConsented()) return;
    final email = _emailController.text.trim();
    final again = _sentTo == email;
    final sent = await _run(() => auth.requestLink(email));
    if (sent && mounted) {
      setState(() {
        _resent = again;
        _sentTo = email;
        _codeController.clear();
      });
      _startWaiting();
    }
  }

  bool _emailIsFine() {
    final fine = emailPattern.hasMatch(_emailController.text.trim());
    if (!fine) Haptics.error();
    setState(
      () => _emailError = fine
          ? null
          : AppLocalizations.of(context).enterValidEmail,
    );
    return fine;
  }

  Future<void> _signIn() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    if (_codeController.text.trim().length != CodeField.length) {
      Haptics.error();
      setState(() => _codeError = l10n.enterCode);
      return;
    }
    final auth = context.read<AuthState>();
    if (!await _ensureConsented()) return;
    final email = _sentTo!;
    final code = _codeController.text.trim();
    // on success the gate swaps this screen for the planner
    await _run(() => auth.signInWithCode(email, code));
  }

  Future<void> _signInWithGoogle() async {
    if (_busy || _googleGaveUp) return;
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthState>();
    if (!await _ensureConsented()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    GoogleCredential? credential;
    String? problem;
    try {
      credential = await signInToGoogle();
      // the window closed without an account: say so instead of nothing
      if (credential == null) problem = l10n.googleSignInNoAccount;
    } on GoogleSignInFailed {
      problem = l10n.googleSignInFailed;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final signedIn =
        credential != null &&
        await _run(() => auth.signInWithGoogle(credential!));
    if (signedIn || !mounted) return;
    setState(() {
      _googleFailures++;
      if (_googleGaveUp) {
        _error = l10n.googleSignInGaveUp;
      } else if (problem != null) {
        _error = problem;
      }
    });
  }

  void _useOtherEmail() {
    context.read<AuthState>().forgetPendingCode();
    setState(() {
      _sentTo = null;
      _error = null;
      _codeError = null;
      _resent = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sentTo = _sentTo;
    return PopScope(
      canPop: sentTo == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _useOtherEmail();
      },
      child: sentTo == null ? _emailStep(l10n) : _codeStep(l10n, sentTo),
    );
  }

  List<Widget> _heading(String title, String body) => [
    const SizedBox(height: 40),
    Semantics(
      header: true,
      child: Text(title, style: AppType.title1.copyWith(color: SkyColors.text)),
    ),
    const SizedBox(height: 16),
    Text(body, style: AppType.body2.copyWith(color: SkyColors.textSecondary)),
    const SizedBox(height: 32),
  ];

  Widget _emailStep(AppLocalizations l10n) {
    final linkFailed = context.watch<AuthState>().linkFailed;
    final problem =
        _emailError ??
        (_googleFailures == 0 ? _error : null) ??
        (linkFailed && _error == null ? l10n.loginLinkUsed : null);
    return SkyScreen(
      key: const ValueKey('email-step'),
      back: widget.onBack == null ? null : SkyBack(onPressed: widget.onBack!),
      top: [
        const Align(alignment: Alignment.centerLeft, child: LogoWithName()),
        ..._heading(l10n.loginTitle, l10n.loginSubtitle),
        SkyField(
          fieldKey: LoginScreen.emailFieldKey,
          label: l10n.emailAddress,
          controller: _emailController,
          hint: l10n.emailHint,
          enabled: !_busy,
          error: _emailError != null,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          onChanged: (v) {
            if (_emailError == null || !emailPattern.hasMatch(v.trim())) return;
            setState(() => _emailError = null);
          },
          onSubmitted: (_) => _sendCode(),
        ),
        if (problem != null) ...[const SizedBox(height: 8), SkyNotice(problem)],
        const SizedBox(height: 24),
      ],
      buttonFrom: 0.52,
      buttons: [
        SkyButton(label: l10n.sendCode, busy: _busy, onPressed: _sendCode),
        if (googleSignInConfigured) ...[
          const SizedBox(height: 16),
          SkySeparator(l10n.orSeparator),
          const SizedBox(height: 16),
          GoogleButton(
            label: l10n.signInWithGoogle,
            onPressed: _busy || _googleGaveUp ? null : _signInWithGoogle,
          ),
          if (_googleFailures > 0 && _error != null) ...[
            const SizedBox(height: 8),
            SkyNotice(_error!),
          ],
        ],
      ],
      footer: Text(
        l10n.noAccountHint,
        textAlign: TextAlign.center,
        style: AppType.label3.copyWith(color: SkyColors.textDark),
      ),
    );
  }

  Widget _codeStep(AppLocalizations l10n, String sentTo) {
    final problem = _codeError ?? _error;
    final minutes = '${_wait ~/ 60}:${'${_wait % 60}'.padLeft(2, '0')}';
    return SkyScreen(
      key: const ValueKey('code-step'),
      back: SkyBack(onPressed: _useOtherEmail),
      top: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0x24FFFFFF),
              borderRadius: BorderRadius.circular(AppRadius.m),
            ),
            child: const Icon(AppIcons.mail, size: 28, color: SkyColors.text),
          ),
        ),
        ..._heading(l10n.codeTitle, l10n.codeSentTo(sentTo)),
        CodeField(
          fieldKey: LoginScreen.codeFieldKey,
          label: l10n.codeFieldLabel,
          controller: _codeController,
          enabled: !_busy,
          error: _codeError != null,
          onChanged: (_) {
            if (_codeError != null) setState(() => _codeError = null);
          },
          onCompleted: _signIn,
        ),
        if (problem != null) ...[const SizedBox(height: 8), SkyNotice(problem)],
        const SizedBox(height: 16),
        Text(
          l10n.codeValidity,
          style: AppType.caption.copyWith(color: SkyColors.textSecondary),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: SkyLink(
            label: _wait > 0 ? l10n.resendIn(minutes) : l10n.resendShort,
            onTap: _busy || _wait > 0 ? null : _sendCode,
          ),
        ),
        if (_resent) SkyNotice(l10n.codeResent, error: false),
        Align(
          alignment: Alignment.centerLeft,
          child: SkyLink(
            label: l10n.useOtherEmail,
            icon: AppIcons.edit,
            onTap: _busy ? null : _useOtherEmail,
          ),
        ),
        const SizedBox(height: 16),
      ],
      buttonFrom: 0.60,
      buttons: [
        SkyButton(label: l10n.signInAction, busy: _busy, onPressed: _signIn),
      ],
    );
  }
}
