import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/data/auth_repository.dart';
import 'package:money_planner/data/session_store.dart';
import 'package:money_planner/l10n/app_localizations.dart';
import 'package:money_planner/screens/lock/lock_gate.dart';
import 'package:money_planner/screens/lock/lock_screen.dart';
import 'package:money_planner/services/auth_service.dart';
import 'package:money_planner/state/auth_state.dart';
import 'package:provider/provider.dart';

import '../support/fake_backend.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> background(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the PIN covers a screen opened on top of the home screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend()
      ..on('POST /auth/logout', (_) => const Reply(null, status: 204));
    final auth = AuthState(AuthRepository(backend.dio(), SessionStore()));
    final key = GlobalKey<NavigatorState>();
    await tester.runAsync(() => AuthService().setPin('123456'));
    await tester.pumpWidget(
      ChangeNotifierProvider<AuthState>.value(
        value: auth,
        child: MaterialApp(
          navigatorKey: key,
          locale: const Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => LockGate(child: child!),
          home: const Text('pulpit'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.text('pulpit'), findsNothing);

    for (final digit in '123456'.split('')) {
      await tester.runAsync(() async {
        await tester.tap(find.byKey(Key('pin-$digit')));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pump();
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsNothing);

    key.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('portfel')),
    );
    await tester.pumpAndSettle();
    expect(find.text('portfel'), findsOneWidget);

    await background(tester);
    expect(find.byType(LockScreen), findsOneWidget);
    expect(find.text('portfel'), findsNothing);

    await tester.tap(find.text('Nie pamiętam PIN-u'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Wyloguj i usuń PIN'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsNothing);
    expect(backend.sent('POST /auth/logout').length, 1);
    expect(await tester.runAsync(() => AuthService().hasPin()), isFalse);
  });

  testWidgets('a longer PIN from before still unlocks', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await AuthService().setPin('12345678');
      await const FlutterSecureStorage().delete(key: 'pin_length');
    });
    var unlocked = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LockScreen(
          auth: AuthService(),
          onUnlocked: () => unlocked = true,
          onForgotten: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final digit in '12345678'.split('')) {
      await tester.tap(find.byKey(Key('pin-$digit')));
      await tester.pump();
    }
    expect(unlocked, isFalse);
    await tester.runAsync(() async {
      await tester.tap(find.text('Odblokuj'));
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    expect(unlocked, isTrue);
  });
}
