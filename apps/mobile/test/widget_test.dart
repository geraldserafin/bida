import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_planner/data/auth_repository.dart';
import 'package:money_planner/data/session_store.dart';
import 'package:money_planner/l10n/app_localizations.dart';
import 'package:money_planner/screens/add_expense/add_expense_screen.dart';
import 'package:money_planner/screens/dashboard/dashboard_screen.dart';
import 'package:money_planner/screens/household/household_screen.dart';
import 'package:money_planner/screens/household/plan_editor_screen.dart';
import 'package:money_planner/screens/history/history_screen.dart';
import 'package:money_planner/screens/login/login_screen.dart';
import 'package:money_planner/screens/recurring/recurring_rules_screen.dart';
import 'package:money_planner/screens/setup_wizard/setup_wizard_screen.dart';
import 'package:money_planner/screens/wallet/wallet_screen.dart';
import 'package:money_planner/state/app_settings.dart';
import 'package:money_planner/state/auth_state.dart';
import 'package:money_planner/state/budget_state.dart';
import 'package:money_planner/theme/app_theme.dart';
import 'package:money_planner/util/dates.dart';
import 'package:money_planner/util/money_format.dart';
import 'package:money_planner/widgets/app_button.dart';
import 'package:money_planner/widgets/skeleton.dart';
import 'package:provider/provider.dart';

import 'support/fake_backend.dart';

Widget app(BudgetState state, FakeBackend backend, {Widget? home}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>(
          create: (_) =>
              AuthState(AuthRepository(backend.dio(), SessionStore())),
        ),
        ChangeNotifierProvider<BudgetState>.value(value: state),
      ],
      child: MaterialApp(
        theme: AppTheme.night,
        locale: const Locale('pl'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home ?? const DashboardScreen(),
      ),
    );

BudgetState stateFor(FakeBackend backend) =>
    BudgetState(repository: backend.repository(), settings: AppSettings());

Future<void> settle(WidgetTester tester, Future<void> Function() act) async {
  await tester.runAsync(() async {
    await act();
    await Future<void>.delayed(const Duration(milliseconds: 200));
  });
  await tester.pumpAndSettle();
}

Future<void> typeAmount(WidgetTester tester, String amount) async {
  for (final key in amount.split('')) {
    await tester.tap(find.byKey(Key('key-$key')));
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => initializeDateFormatting('pl'));
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('a loading indicator before the state loads', (tester) async {
    phone(tester);
    final backend = FakeBackend();
    await tester.pumpWidget(app(stateFor(backend), backend));
    expect(find.byType(LoadingRows), findsOneWidget);
    expect(backend.requests, isEmpty);
  });

  testWidgets('the app start runs first; a retry when it fails', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()
      ..on('POST /sync', (_) => const Reply.unreachable());
    final state = stateFor(backend);
    await tester.pumpWidget(app(state, backend));
    await tester.runAsync(state.load);
    await tester.pump();
    expect(find.text('Spróbuj ponownie'), findsOneWidget);

    backend.household(walletMinor: 123456);
    await tester.tap(find.text('Spróbuj ponownie'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(state.loadError, isNull);
    expect(backend.requests.where((r) => r.route == 'POST /sync').length, 2);
    // the wallet as of today
    expect(find.textContaining('234,56'), findsWidgets);
    expect(find.text('Dom'), findsOneWidget);
  });

  testWidgets('no household yet: the wizard', (tester) async {
    phone(tester);
    final backend = FakeBackend()
      ..household()
      ..on('GET /households', (_) => const Reply([]))
      ..on('GET /overview', (_) => Reply(overviewJson(households: false)));
    final state = stateFor(backend);
    await tester.pumpWidget(app(state, backend));
    await tester.runAsync(state.load);
    await tester.pumpAndSettle();
    expect(find.text('Zaczynamy'), findsWidgets);
  });

  testWidgets('the to-do list has a button per item', (tester) async {
    phone(tester);
    final backend = FakeBackend()
      ..household(
        todo: [todoJson('t1', 'expense_not_fit', amountMinor: 120000)],
      );
    final state = stateFor(backend);
    await tester.pumpWidget(app(state, backend));
    await tester.runAsync(state.load);
    await tester.pumpAndSettle();
    expect(find.textContaining('Do załatwienia'), findsOneWidget);
    expect(find.textContaining('Czynsz'), findsOneWidget);
    expect(find.text('Dodaj wydatek'), findsWidgets);
  });

  testWidgets('a too small plan: bring money from the wallet and raise it', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household(walletMinor: 10000);
    backend.on('POST /households/h1/expenses', (r) {
      final body = r.body! as Map;
      if (body['decision'] == null) {
        return Reply.error(409, 'PlanTooSmall', {
          'envelopeId': 'e1',
          'planShortMinor': 2500,
          'freeMinor': 0,
          'balanceMinor': 0,
          'transferMinor': 2500,
        });
      }
      return Reply(expenseResultJson(2500), status: 201);
    });
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: const AddExpenseScreen()),
    );
    await tester.pump(const Duration(milliseconds: 500));

    await typeAmount(tester, '25');
    await tester.tap(find.text('Jedzenie'));
    await tester.pump();
    await tester.tap(find.text('Zapisz'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Trzeba podnieść plan'), findsOneWidget);
    await tester.tap(find.textContaining('Dołóż'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final sent = backend
        .sent('POST /households/h1/expenses')
        .map((r) => r.body! as Map);
    expect(sent.length, 2);
    expect(sent.last['decision'], {
      'raisePlan': true,
      'transferMinor': 2500,
      'allowNegativeWallet': false,
    });
  });

  testWidgets('the next period opens only after asking', (tester) async {
    phone(tester);
    final backend = FakeBackend()..household();
    backend
      ..on(
        'POST /households/h1/periods/next',
        (_) => Reply(
          periodJson(
            id: 'p2',
            status: 'next',
            startsOn: '2026-08-01',
            endsOn: '2026-08-31',
          ),
          status: 201,
        ),
      )
      ..on('GET /periods/p2', (_) => Reply(summaryJson()));
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(app(state, backend, home: const HouseholdScreen()));
    await tester.pumpAndSettle();

    // ( < ) ( 1.07 – 31.07 ) ( + ): no period before, the next one not open
    final july = formatRange(DateTime(2026, 7), DateTime(2026, 7, 31));
    expect(find.text(july), findsOneWidget);
    await tester.tap(find.byTooltip('Otwórz następny okres'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(formatLongDay(DateTime(2026, 8))),
      findsOneWidget,
    );
    expect(backend.sent('POST /households/h1/periods/next'), isEmpty);

    await tester.tap(find.widgetWithText(AppButton, 'Otwórz następny okres'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(backend.sent('POST /households/h1/periods/next').length, 1);
  });

  testWidgets('tapping an envelope adds an expense to it', (tester) async {
    phone(tester);
    final backend = FakeBackend()..household();
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(app(state, backend, home: const HouseholdScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Jedzenie'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Jedzenie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jedzenie'));
    await tester.pumpAndSettle();
    final screen = tester.widget<AddExpenseScreen>(
      find.byType(AddExpenseScreen),
    );
    expect(screen.initialEnvelopeId, 'e1');
  });

  testWidgets('the plan editor starts empty and counts the free money', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    backend
      ..on('GET /periods/p1', (_) => Reply(summaryJson(balanceMinor: 50000)))
      ..on(
        'PUT /periods/p1/plans/e1',
        (_) => Reply(summaryJson(balanceMinor: 50000)),
      );
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: PlanEditorScreen(summary: state.summary!)),
    );
    await tester.pump();

    final field = find.byKey(PlanEditorScreen.fieldKey('e1'));
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(find.textContaining('500,00'), findsWidgets);
    await tester.enterText(field, '300');
    await tester.pump();
    expect(find.textContaining('200,00'), findsOneWidget);

    await tester.tap(find.text('Zapisz plan'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(milliseconds: 500));
    final sent = backend.sent('PUT /periods/p1/plans/e1').toList();
    expect(sent.length, 1);
    expect((sent.single.body! as Map)['amountMinor'], 30000);
  });

  testWidgets('a plan typed with a space is kept, a word is refused', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    backend
      ..on('GET /periods/p1', (_) => Reply(summaryJson(balanceMinor: 500000)))
      ..on(
        'PUT /periods/p1/plans/e1',
        (_) => Reply(summaryJson(balanceMinor: 500000)),
      );
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: PlanEditorScreen(summary: state.summary!)),
    );
    final field = find.byKey(PlanEditorScreen.fieldKey('e1'));
    await tester.enterText(field, 'dużo');
    await tester.pump();
    expect(find.textContaining('To nie jest kwota'), findsOneWidget);
    await tester.tap(find.text('Zapisz plan'));
    expect(backend.sent('PUT /periods/p1/plans/e1'), isEmpty);

    await tester.enterText(field, '1 300');
    await tester.pump();
    await settle(tester, () => tester.tap(find.text('Zapisz plan')));
    final sent = backend.sent('PUT /periods/p1/plans/e1').single;
    expect((sent.body! as Map)['amountMinor'], 130000);
  });

  testWidgets('an expense without an envelope says what is missing', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: const AddExpenseScreen()),
    );
    await tester.pump();
    await typeAmount(tester, '50');
    await tester.tap(find.text('Zapisz'));
    await tester.pump();
    expect(find.text('Wybierz kopertę'), findsOneWidget);
    expect(backend.sent('POST /households/h1/expenses'), isEmpty);
  });

  testWidgets('the wizard saves once, at the end, also after going back', (
    tester,
  ) async {
    phone(tester);
    var made = false;
    final backend = FakeBackend()..household();
    backend
      ..on('GET /households', (_) => Reply([if (made) householdJson()]))
      ..on('GET /overview', (_) => Reply(overviewJson(households: made)))
      ..on('POST /households', (_) {
        made = true;
        return Reply(householdJson());
      })
      ..on('POST /wallet/incomes', (_) => Reply(incomeJson(500000)))
      ..on('POST /periods/p1/transfers', (_) => Reply(moveJson(400000)));
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: const SetupWizardScreen()),
    );
    Future<void> next() => settle(tester, () => tester.tap(find.text('Dalej')));
    Future<void> type(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pump();
    }

    await next();
    await tester.enterText(find.byType(TextField), 'Oszczędności');
    await next();
    await settle(tester, () => tester.tap(find.text('Wstecz')));
    expect(find.text('Oszczędności'), findsOneWidget);
    await next();
    await typeAmount(tester, '5000');
    await next();
    await settle(tester, () => tester.tap(find.text('Wstecz')));
    await next();
    await type('6000');
    await next();
    expect(find.textContaining('Dodać brakujące'), findsOneWidget);
    await settle(tester, () => tester.tap(find.text('Anuluj')));
    expect(backend.sent('POST /households'), isEmpty);
    await type('4000');
    await next();

    expect(find.text('Gotowe'), findsOneWidget);
    final household = backend.sent('POST /households').single.body! as Map;
    expect(household['envelopes'], ['Mieszkanie i rachunki', 'Oszczędności']);
    final income = backend.sent('POST /wallet/incomes').single.body! as Map;
    expect(income['amountMinor'], 500000);
    final transfer =
        backend.sent('POST /periods/p1/transfers').single.body! as Map;
    expect(transfer['amountMinor'], 400000);
  });

  testWidgets('the wizard adds the missing money once, also after a retry', (
    tester,
  ) async {
    phone(tester);
    var made = false;
    var refuse = true;
    final backend = FakeBackend()..household();
    backend
      ..on('GET /households', (_) => Reply([if (made) householdJson()]))
      ..on('GET /overview', (_) => Reply(overviewJson(households: made)))
      ..on('POST /households', (_) {
        made = true;
        return Reply(householdJson());
      })
      ..on('POST /wallet/incomes', (_) => Reply(incomeJson(15000)))
      ..on(
        'POST /periods/p1/transfers',
        (_) => refuse ? const Reply.unreachable() : Reply(moveJson(15000)),
      );
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: const SetupWizardScreen()),
    );
    Future<void> next() => settle(tester, () => tester.tap(find.text('Dalej')));

    await next();
    await next();
    await typeAmount(tester, '100');
    await tester.pump();
    await next();
    await tester.enterText(find.byType(TextField), '150');
    await tester.pump();
    await next();
    await settle(tester, () => tester.tap(find.textContaining('i wpłać')));
    expect(find.text('Gotowe'), findsNothing);

    refuse = false;
    await next();
    expect(find.textContaining('Dodać brakujące'), findsNothing);
    expect(find.text('Gotowe'), findsOneWidget);
    final income = backend.sent('POST /wallet/incomes').single.body! as Map;
    expect(income['amountMinor'], 15000);
  });

  testWidgets('the first period end and the start of the weeks are fields', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(
      app(state, backend, home: const SetupWizardScreen()),
    );
    await tester.tap(find.text('Co N tygodni'));
    await tester.pumpAndSettle();
    expect(find.text('Początek okresu'), findsOneWidget);
    await tester.tap(find.text('Ręcznie'));
    await tester.pumpAndSettle();
    expect(find.text('Koniec pierwszego okresu'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(AppIcons.calendarToday));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.calendarToday));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDatePicker), findsOneWidget);
  });

  testWidgets('a transfer above the wallet offers to add the missing money', (
    tester,
  ) async {
    phone(tester);
    var walletMinor = 10000;
    final backend = FakeBackend()..household();
    backend
      ..on(
        'GET /overview',
        (_) => Reply(overviewJson(walletMinor: walletMinor)),
      )
      ..on('POST /wallet/incomes', (r) {
        walletMinor += (r.body! as Map)['amountMinor'] as int;
        return Reply(incomeJson(5000));
      })
      ..on(
        'POST /periods/p1/transfers',
        (r) => (r.body! as Map)['amountMinor'] as int > walletMinor
            ? Reply.error(409, 'NotEnoughMoney', {
                'availableMinor': walletMinor,
              })
            : Reply(moveJson(15000)),
      );
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await settle(
      tester,
      () =>
          tester.pumpWidget(app(state, backend, home: const HouseholdScreen())),
    );
    await settle(tester, () => tester.tap(find.text('Wpłać')));
    await typeAmount(tester, '150');
    await settle(tester, () => tester.tap(find.text('Przelej')));
    expect(find.textContaining('Dodać brakujące'), findsOneWidget);
    expect(backend.sent('POST /wallet/incomes'), isEmpty);

    await settle(tester, () => tester.tap(find.textContaining('i wpłać')));
    final income = backend.sent('POST /wallet/incomes').single.body! as Map;
    expect(income['amountMinor'], 5000);
    expect(backend.sent('POST /periods/p1/transfers').length, 2);
    expect(find.textContaining('Dodać brakujące'), findsNothing);
  });

  testWidgets(
    'with no rules yet each kind explains itself and opens its form',
    (tester) async {
      phone(tester);
      final backend = FakeBackend()
        ..household()
        ..on('GET /recurring-rules', (_) => const Reply([]));
      final state = stateFor(backend);
      await tester.runAsync(state.load);
      await settle(
        tester,
        () => tester.pumpWidget(
          app(state, backend, home: const RecurringRulesScreen()),
        ),
      );
      expect(find.textContaining('Zastosuj wszystkie'), findsNothing);
      await settle(
        tester,
        () => tester.tap(find.textContaining('Np. wypłata')),
      );
      expect(find.textContaining('Szacowany: wejdzie'), findsOneWidget);

      await tester.ensureVisible(find.text('Co N tygodni'));
      await tester.tap(find.text('Co N tygodni'));
      await tester.pumpAndSettle();
      expect(find.text('Początek'), findsOneWidget);
      await tester.ensureVisible(find.byIcon(AppIcons.calendarToday));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.calendarToday));
      await tester.pumpAndSettle();
      expect(find.byType(CalendarDatePicker), findsOneWidget);
    },
  );

  testWidgets('the history is of the current period, whatever is planned', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    final next = periodJson(
      id: 'p2',
      status: 'next',
      startsOn: '2026-08-01',
      endsOn: '2026-08-31',
    );
    backend
      ..on(
        'GET /households',
        (_) => Reply([
          {...householdJson(), 'next': next},
        ]),
      )
      ..on('GET /households/h1/periods', (_) => Reply([next, periodJson()]))
      ..on('GET /periods/p2', (_) => Reply({...summaryJson(), 'period': next}))
      ..on('GET /expenses', (_) => const Reply([]));
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.runAsync(() => state.showPeriod('p2'));
    expect(state.summary!.period.id, 'p2');
    expect(state.currentSummary!.period.id, 'p1');
    await settle(
      tester,
      () => tester.pumpWidget(app(state, backend, home: const HistoryScreen())),
    );
    expect(backend.sent('GET /expenses').last.query['periodId'], 'p1');
    expect(find.textContaining('lip'), findsNothing);
    expect(find.text('Brak wydatków w tym okresie'), findsOneWidget);
  });

  testWidgets('an income refused by the server says so above the sheet', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    backend
      ..on('GET /wallet/entries', (_) => const Reply([]))
      ..on('POST /wallet/incomes', (_) => Reply.error(422, 'Invalid'));
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await settle(
      tester,
      () => tester.pumpWidget(app(state, backend, home: const WalletScreen())),
    );
    await settle(tester, () => tester.tap(find.text('Dodaj przychód')));
    await tester.tap(find.text('Zapisz'));
    await tester.pump();
    expect(find.text('Wpisz kwotę większą niż 0 zł.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '100');
    await settle(tester, () => tester.tap(find.text('Zapisz')));
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.textContaining('Serwer nie przyjął'), findsOneWidget);
  });

  testWidgets('a salary taken early names its day and asks first', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household();
    backend
      ..on(
        'GET /recurring-rules',
        (_) => Reply([ruleJson(nextOn: '2099-01-28')]),
      )
      ..on(
        'POST /recurring-rules/r1/apply',
        (_) => const Reply({'applied': 1, 'todo': 0}),
      );
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await settle(
      tester,
      () => tester.pumpWidget(
        app(state, backend, home: const RecurringRulesScreen()),
      ),
    );
    await settle(tester, () => tester.tap(find.text('Zastosuj teraz')));
    expect(find.textContaining('28 stycznia 2099'), findsOneWidget);
    expect(backend.sent('POST /recurring-rules/r1/apply'), isEmpty);
    await settle(tester, () => tester.tap(find.text('Dodaj')));
    expect(backend.sent('POST /recurring-rules/r1/apply').length, 1);
  });

  testWidgets('the address can be changed after the code was sent', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()
      ..on('POST /auth/magic-link', (_) => const Reply(null, status: 204));
    final state = stateFor(backend);
    await tester.pumpWidget(app(state, backend, home: const LoginScreen()));
    await tester.enterText(
      find.byKey(LoginScreen.emailFieldKey),
      'ann@example.com',
    );
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(LoginScreen.consentKey));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(LoginScreen.codeFieldKey), findsOneWidget);

    await tester.tap(find.text('Użyj innego adresu'));
    await tester.pumpAndSettle();
    expect(find.byKey(LoginScreen.codeFieldKey), findsNothing);
    expect(find.text('ann@example.com'), findsOneWidget);
    expect(find.text('Wyślij kod'), findsOneWidget);
  });

  testWidgets('an added expense can be undone from the message', (
    tester,
  ) async {
    phone(tester);
    final backend = FakeBackend()..household(walletMinor: 10000);
    backend
      ..on(
        'POST /households/h1/expenses',
        (_) => Reply(expenseResultJson(2500), status: 201),
      )
      ..on('DELETE /expenses/x1', (_) => const Reply(null, status: 204));
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(app(state, backend, home: const HouseholdScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Jedzenie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jedzenie'));
    await tester.pumpAndSettle();
    await typeAmount(tester, '25');
    await settle(tester, () => tester.tap(find.text('Zapisz')));

    expect(find.byType(AddExpenseScreen), findsNothing);
    expect(find.textContaining('Dodano wydatek'), findsOneWidget);
    await settle(tester, () => tester.tap(find.text('Cofnij')));
    expect(backend.sent('DELETE /expenses/x1').length, 1);
    expect(find.text('Usunięto wydatek'), findsOneWidget);
  });

  testWidgets('leaving a typed expense asks first', (tester) async {
    phone(tester);
    final backend = FakeBackend()..household();
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(app(state, backend, home: const HouseholdScreen()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Jedzenie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jedzenie'));
    await tester.pumpAndSettle();
    await typeAmount(tester, '25');
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('Odrzucić zmiany?'), findsOneWidget);
    await tester.tap(find.text('Wróć do edycji'));
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseScreen), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Odrzuć'));
    await tester.pumpAndSettle();
    expect(find.byType(AddExpenseScreen), findsNothing);
  });

  testWidgets('amounts are hidden and shown with one tap', (tester) async {
    phone(tester);
    addTearDown(() => amountsHidden = false);
    final backend = FakeBackend()..household(walletMinor: 123456);
    final state = stateFor(backend);
    await tester.runAsync(state.load);
    await tester.pumpWidget(app(state, backend));
    await tester.pumpAndSettle();
    expect(find.textContaining('1234'), findsOneWidget);
    await settle(tester, () => tester.tap(find.byTooltip('Ukryj kwoty')));
    expect(find.textContaining('1234'), findsNothing);
    expect(find.textContaining('••••'), findsWidgets);
    await settle(tester, () => tester.tap(find.byTooltip('Pokaż kwoty')));
    expect(find.textContaining('1234'), findsOneWidget);
  });
}
