import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/data/auth_repository.dart';
import 'package:money_planner/data/session_store.dart';
import 'package:money_planner/l10n/app_localizations.dart';
import 'package:money_planner/screens/login/login_screen.dart';
import 'package:money_planner/state/auth_state.dart';
import 'package:provider/provider.dart';

import '../support/fake_backend.dart';

void main() {
  late FakeBackend backend;
  late AuthState auth;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    backend = FakeBackend();
    auth = AuthState(AuthRepository(backend.dio(), SessionStore()));
  });

  tearDown(() => auth.dispose());

  Future<void> open(WidgetTester tester) {
    // the phone of the design, so the whole form is on screen
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: const MaterialApp(
          locale: Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
  }

  testWidgets('asks for the address, then for the code, then signs in', (
    tester,
  ) async {
    backend.on('POST /auth/magic-link', (_) => const Reply(null, status: 204));
    backend.on(
      'POST /auth/magic-link/code',
      (_) => Reply({'user': userJson('ann@example.com'), 'token': 'secret'}),
    );
    await open(tester);

    // a malformed address is not sent
    await tester.enterText(find.byKey(LoginScreen.emailFieldKey), 'ann');
    await tester.tap(find.text('Wyślij kod'));
    await tester.pump();
    expect(find.text('Podaj poprawny adres e-mail'), findsOneWidget);
    expect(backend.requests, isEmpty);

    // valid email opens the consent dialog; cancelling blocks sending
    await tester.enterText(
      find.byKey(LoginScreen.emailFieldKey),
      ' ann@example.com ',
    );
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    expect(find.byKey(LoginScreen.consentKey), findsOneWidget);

    await tester.tap(find.text('Anuluj'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bez Twojej zgody nie możemy Cię zalogować.'),
      findsOneWidget,
    );
    expect(backend.requests, isEmpty);

    // confirming the consent dialog sends the code
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(LoginScreen.consentKey));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Wysłaliśmy kod na ann@example.com'),
      findsOneWidget,
    );
    expect(backend.sent('POST /auth/magic-link').single.body, {
      'email': 'ann@example.com',
    });

    await tester.enterText(find.byKey(LoginScreen.codeFieldKey), '123456');
    await tester.runAsync(() async {
      await tester.tap(find.text('Zaloguj się'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    expect(auth.isSignedIn, isTrue);
  });

  testWidgets('says when the code is wrong', (tester) async {
    backend.on('POST /auth/magic-link', (_) => const Reply(null, status: 204));
    backend.on(
      'POST /auth/magic-link/code',
      (_) => Reply.error(401, 'InvalidLogin'),
    );
    await open(tester);
    await tester.enterText(
      find.byKey(LoginScreen.emailFieldKey),
      'ann@example.com',
    );
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.byKey(LoginScreen.consentKey));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(LoginScreen.codeFieldKey), '000000');
    await tester.runAsync(() async {
      await tester.tap(find.text('Zaloguj się'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();

    expect(find.text('Kod jest zły albo wygasł.'), findsOneWidget);
    expect(auth.isSignedIn, isFalse);
  });

  testWidgets('is back on the code step after the app was closed', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({
      'login_code_email': 'ann@example.com',
      'login_code_sent_at': DateTime.now()
          .subtract(const Duration(minutes: 5))
          .toUtc()
          .toIso8601String(),
    });
    await tester.runAsync(() async {
      await open(tester);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();

    expect(
      find.textContaining('Wysłaliśmy kod na ann@example.com'),
      findsOneWidget,
    );
    expect(find.byKey(LoginScreen.codeFieldKey), findsOneWidget);
  });

  testWidgets('forgets a code that no longer works', (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'login_code_email': 'ann@example.com',
      'login_code_sent_at': DateTime.now()
          .subtract(const Duration(minutes: 20))
          .toUtc()
          .toIso8601String(),
    });
    await tester.runAsync(() async {
      await open(tester);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();

    expect(find.text('Wyślij kod'), findsOneWidget);
    expect(find.byKey(LoginScreen.codeFieldKey), findsNothing);
  });
}
