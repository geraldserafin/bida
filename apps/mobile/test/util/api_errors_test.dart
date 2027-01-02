import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/data/api_exception.dart';
import 'package:money_planner/l10n/app_localizations.dart';
import 'package:money_planner/util/api_errors.dart';

void main() {
  group('emailPattern', () {
    test('accepts valid e-mail addresses', () {
      for (final text in [
        'ania@example.com',
        'a.b@firma.pl',
        'x+tag@mail.co.uk',
      ]) {
        expect(emailPattern.hasMatch(text), true, reason: text);
      }
    });

    test('rejects invalid e-mail addresses', () {
      for (final text in [
        '',
        'ania',
        'ania@',
        '@example.com',
        'ania@example',
        'ania @example.com',
        'ania@exa mple.com',
        'ania@@example.com',
      ]) {
        expect(emailPattern.hasMatch(text), false, reason: text);
      }
    });
  });

  group('apiErrorMessage', () {
    final l10n = lookupAppLocalizations(const Locale('pl'));

    String message(ApiFailure failure) =>
        apiErrorMessage(l10n, ApiException(failure));

    test('each failure gets its own message', () {
      expect(message(ApiFailure.unreachable), l10n.errorUnreachable);
      expect(message(ApiFailure.notFound), l10n.errorNotFound);
      expect(message(ApiFailure.conflict), l10n.errorConflict);
      expect(message(ApiFailure.invalid), l10n.errorInvalid);
      expect(message(ApiFailure.server), l10n.errorServer);
      expect(message(ApiFailure.unauthorized), l10n.errorUnauthorized);
      expect(message(ApiFailure.rateLimited), l10n.errorRateLimited);
    });

    test('no two failures share a message', () {
      final messages = ApiFailure.values.map(message).toSet();
      expect(messages.length, ApiFailure.values.length);
    });

    test('tells the user to sign in again when the session is over', () {
      expect(
        message(ApiFailure.unauthorized),
        'Sesja wygasła. Zaloguj się ponownie.',
      );
    });
  });

  group('attempt', () {
    Future<BuildContext> open(WidgetTester tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('pl'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (c) {
                context = c;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      return context;
    }

    testWidgets('says yes and shows nothing when the request works', (
      tester,
    ) async {
      final context = await open(tester);
      final ok = await attempt(context, () async {});
      await tester.pump();
      expect(ok, true);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('says no and tells the user why when the server fails', (
      tester,
    ) async {
      final context = await open(tester);
      final ok = await attempt(context, () async {
        throw const ApiException(ApiFailure.unreachable);
      });
      await tester.pump();
      expect(ok, false);
      expect(
        find.text(
          'Brak połączenia z serwerem. Sprawdź internet i spróbuj ponownie.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('does not hide errors that are not from the server', (
      tester,
    ) async {
      final context = await open(tester);
      await expectLater(
        attempt(context, () async {
          throw StateError('a bug');
        }),
        throwsStateError,
      );
    });
  });
}
