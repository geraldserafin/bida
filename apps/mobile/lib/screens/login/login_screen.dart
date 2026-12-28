import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../data/api_exception.dart';
import '../../data/google_credential.dart';
import '../../data/google_sign_in.dart';
import '../../l10n/app_localizations.dart';
import '../../state/auth_state.dart';
import '../../theme/app_theme.dart';
import '../../util/api_errors.dart';
import '../../widgets/app_button.dart';
import '../../widgets/google_button.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/logo_box.dart';

/// Signing in without a password: the user gets a code (and a link) by e-mail
/// and types the code here, or continues with Google. Either way they first
/// accept how their data is processed.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const emailFieldKey = Key('login-email');
  static const codeFieldKey = Key('login-code');
  static const consentKey = Key('login-consent');

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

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

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  /// False, with the reason under the form, until the consent is ticked.
  Future<bool> _ensureConsented() async {
    if (_consent) return true;

    final l10n = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.consentTitle),
        content: SingleChildScrollView(
          child: Text(
            l10n.consent,
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          FilledButton(
            key: LoginScreen.consentKey,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.consentAccept),
          ),
        ],
      ),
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
    });
    try {
      await action();
      return true;
    } on ApiException catch (error) {
      if (!mounted) return false;
      setState(
        () => _error = switch (error.tag) {
          'InvalidLogin' => l10n.invalidCode,
          'TooManyRequests' => l10n.tooManyCodes,
          _ => apiErrorMessage(l10n, error),
        },
      );
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    // sending again needs no code yet, and the address was checked before
    if (_sentTo == null && !_formKey.currentState!.validate()) return;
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
    }
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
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
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = AppColors.of(context);
    final sentTo = _sentTo;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 52, 24, 32),
            child: ConstrainedBox(
              // fill the screen so the buttons sit at the bottom
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 84,
              ),
              child: IntrinsicHeight(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: LogoBox(),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.loginHeadline,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        sentTo == null
                            ? l10n.loginSubtitle
                            : l10n.codeSentTo(sentTo),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: c.textMuted,
                        ),
                      ),
                      if (sentTo == null &&
                          _error == null &&
                          context.watch<AuthState>().linkFailed) ...[
                        const SizedBox(height: 12),
                        Text(
                          l10n.loginLinkUsed,
                          style: TextStyle(color: c.danger, fontSize: 14),
                        ),
                      ],
                      const SizedBox(height: 24),
                      LabeledField(
                        fieldKey: LoginScreen.emailFieldKey,
                        label: l10n.emailAddress,
                        controller: _emailController,
                        // changing the address goes back to sending a code
                        enabled: !_busy,
                        onChanged: (v) {
                          if (_sentTo != null && v.trim() != _sentTo) {
                            _useOtherEmail();
                          }
                        },
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.done,
                        autofocus: true,
                        validator: (v) =>
                            emailPattern.hasMatch((v ?? '').trim())
                            ? null
                            : l10n.enterValidEmail,
                        onSubmitted: (_) => _sendCode(),
                      ),
                      if (sentTo != null) ..._codePart(l10n, c),
                      const Spacer(),
                      const SizedBox(height: 24),
                      AppButton(
                        label: sentTo == null
                            ? l10n.sendCode
                            : l10n.signInAction,
                        busy: _busy,
                        onPressed: sentTo == null ? _sendCode : _signIn,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _error!,
                          style: TextStyle(color: c.danger, fontSize: 14),
                        ),
                      ],
                      if (googleSignInConfigured && sentTo == null) ...[
                        const SizedBox(height: 24),
                        _OrDivider(label: l10n.orSeparator),
                        const SizedBox(height: 24),
                        GoogleButton(
                          label: l10n.signInWithGoogle,
                          onPressed: _busy || _googleGaveUp
                              ? null
                              : _signInWithGoogle,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _codePart(AppLocalizations l10n, AppColors c) {
    final caption = Theme.of(context).textTheme.bodySmall;
    final link = caption?.copyWith(
      color: c.text,
      decoration: TextDecoration.underline,
      decorationColor: c.textMuted,
    );
    return [
      const SizedBox(height: 24),
      LabeledField(
        fieldKey: LoginScreen.codeFieldKey,
        label: l10n.codeFieldLabel,
        controller: _codeController,
        keyboardType: TextInputType.number,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        autofocus: true,
        validator: (v) => (v ?? '').trim().length == 6 ? null : l10n.enterCode,
        onSubmitted: (_) => _signIn(),
      ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 4,
        runSpacing: 4,
        children: [
          Text(l10n.codeValidity, style: caption),
          GestureDetector(
            onTap: _busy ? null : _sendCode,
            child: Text(l10n.resendShort, style: link),
          ),
        ],
      ),
      if (_resent) ...[
        const SizedBox(height: 8),
        Text(l10n.codeResent, style: TextStyle(color: c.accent, fontSize: 13)),
      ],
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: _busy ? null : _useOtherEmail,
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: Text(l10n.useOtherEmail),
        ),
      ),
    ];
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Row(
      children: [
        Expanded(child: Divider(height: 1, color: c.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(child: Divider(height: 1, color: c.border)),
      ],
    );
  }
}
