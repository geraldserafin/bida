import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/auth_state.dart';
import '../../theme/app_theme.dart';
import 'login_screen.dart';
import 'welcome_screen.dart';

class SignInFlow extends StatefulWidget {
  const SignInFlow({super.key});

  @override
  State<SignInFlow> createState() => _SignInFlowState();
}

class _SignInFlowState extends State<SignInFlow> {
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthState>();
    _started = auth.linkFailed;
    auth.pendingCodeEmail().then((email) {
      if (email != null && mounted) setState(() => _started = true);
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_started,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) setState(() => _started = false);
    },
    child: AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.d400),
      switchInCurve: AppMotion.drift,
      switchOutCurve: AppMotion.drift,
      child: _started
          ? LoginScreen(onBack: () => setState(() => _started = false))
          : WelcomeScreen(onStart: () => setState(() => _started = true)),
    ),
  );
}
