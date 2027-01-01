import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'data/auth_repository.dart';
import 'data/budget_repository.dart';
import 'l10n/app_localizations.dart';
import 'screens/home/home_shell.dart';
import 'screens/lock/lock_gate.dart';
import 'screens/login/auth_gate.dart';
import 'state/app_settings.dart';
import 'state/auth_state.dart';
import 'state/budget_state.dart';
import 'theme/app_theme.dart';
import 'widgets/phone_frame.dart';

/// Root widget: provides app-wide state and wires up theming, localization
/// (Polish by default) and the home screen.
class MoneyPlannerApp extends StatefulWidget {
  const MoneyPlannerApp({
    super.key,
    required this.settings,
    required this.repository,
    required this.auth,
    this.linkToken,
  });

  final AppSettings settings;
  final BudgetRepository repository;
  final AuthRepository auth;

  /// The token of the sign-in link the browser app was opened from, if any.
  final String? linkToken;

  @override
  State<MoneyPlannerApp> createState() => _MoneyPlannerAppState();
}

class _MoneyPlannerAppState extends State<MoneyPlannerApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AuthState _auth = AuthState(widget.auth);

  @override
  void initState() {
    super.initState();
    _auth.addListener(_closeScreensWhenSignedOut);
    _auth.restore(linkToken: widget.linkToken);
  }

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  /// Screens opened on top of the home screen would hide the sign-in screen.
  void _closeScreensWhenSignedOut() {
    if (_auth.status == AuthStatus.signedOut) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
  }

  // Desktop mice send back/forward as extra pointer buttons; Flutter doesn't
  // pop on them by default, so wire the back button to Navigator.maybePop.
  // On phones the OS back button/gesture already works.
  void _onPointerDown(PointerDownEvent event) {
    if (event.buttons == kBackMouseButton) {
      _navigatorKey.currentState?.maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: widget.repository),
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider.value(value: widget.settings),
        // loads the data once somebody is signed in, forgets it on sign-out
        ChangeNotifierProxyProvider<AuthState, BudgetState>(
          create: (_) => BudgetState(
            repository: widget.repository,
            settings: widget.settings,
          ),
          update: (_, auth, budget) => budget!..signedIn(auth.isSignedIn),
        ),
      ],
      child: Consumer<AppSettings>(
        builder: (context, settings, _) => Listener(
          onPointerDown: _onPointerDown,
          child: MaterialApp(
            navigatorKey: _navigatorKey,
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.night,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations:
                    settings.reduceMotion ||
                    MediaQuery.disableAnimationsOf(context),
              ),
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
                child: kIsWeb
                    ? PhoneFrame(child: LockGate(child: child!))
                    : _ContentWidth(child: LockGate(child: child!)),
              ),
            ),
            locale: const Locale('pl'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AuthGate(child: HomeShell()),
          ),
        ),
      ),
    );
  }
}

class _ContentWidth extends StatelessWidget {
  const _ContentWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= maxContentWidth) return child;
    return ColoredBox(
      color: Brand.night,
      child: Center(
        child: SizedBox(
          width: maxContentWidth,
          child: MediaQuery(
            data: media.copyWith(
              size: Size(maxContentWidth, media.size.height),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
