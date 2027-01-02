import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_planner/data/api_exception.dart';

DioException dioError({int? status, Object? body}) {
  final request = RequestOptions(path: '/test');
  return DioException(
    requestOptions: request,
    response: status == null
        ? null
        : Response(requestOptions: request, statusCode: status, data: body),
  );
}

void main() {
  group('ApiException.from', () {
    test('turns each HTTP status into a failure the app understands', () {
      const expected = {
        404: ApiFailure.notFound,
        401: ApiFailure.unauthorized,
        409: ApiFailure.conflict,
        429: ApiFailure.rateLimited,
        400: ApiFailure.invalid,
        422: ApiFailure.invalid,
        500: ApiFailure.server,
        503: ApiFailure.server,
      };
      expected.forEach((status, failure) {
        final error = ApiException.from(dioError(status: status));
        expect(error.failure, failure, reason: '$status');
        expect(error.status, status);
      });
    });

    test('no answer at all means the server is unreachable', () {
      final error = ApiException.from(dioError());
      expect(error.failure, ApiFailure.unreachable);
      expect(error.status, isNull);
    });

    test('keeps the tag and the details of the error body', () {
      final error = ApiException.from(
        dioError(
          status: 409,
          body: {'_tag': 'NotEnoughMoney', 'availableMinor': 2500},
        ),
      );
      expect(error.tag, 'NotEnoughMoney');
      expect(error.availableMinor, 2500);
    });

    test('a body that is not JSON gives no tag and no details', () {
      final error = ApiException.from(
        dioError(status: 502, body: '<html>Bad Gateway</html>'),
      );
      expect(error.failure, ApiFailure.server);
      expect(error.tag, isNull);
      expect(error.details, isEmpty);
    });
  });

  group('details', () {
    test('read the amounts of the money rules', () {
      const error = ApiException(
        ApiFailure.conflict,
        details: {
          'transferMinor': 1000,
          'planShortMinor': 500,
          'freeMinor': 300,
          'balanceMinor': 200,
          'walletMinor': -100,
          'neededMinor': 700,
        },
      );
      expect(error.transferMinor, 1000);
      expect(error.planShortMinor, 500);
      expect(error.freeMinor, 300);
      expect(error.balanceMinor, 200);
      expect(error.walletMinor, -100);
      expect(error.neededMinor, 700);
    });

    test('are null when the server did not send them', () {
      const error = ApiException(ApiFailure.conflict);
      expect(error.availableMinor, isNull);
      expect(error.walletMinor, isNull);
    });
    test('skip broken entries and fill in what is missing', () {
      const error = ApiException(
        ApiFailure.conflict,
        details: {
          'entries': [
            'not an entry',
            {'shareMinor': -500},
          ],
        },
      );
      expect(error.negativeShares, hasLength(1));
      expect(error.negativeShares.single.name, '');
      expect(error.negativeShares.single.household, '');
      expect(error.negativeShares.single.shareMinor, -500);
    });

    test('there are no shares without entries', () {
      const error = ApiException(ApiFailure.conflict);
      expect(error.negativeShares, isEmpty);
    });
  });

  group('guard', () {
    test('gives back the result when the request works', () async {
      expect(await guard(() async => 42), 42);
    });

    test('turns an error of the connection into an ApiException', () async {
      await expectLater(
        guard(() async => throw dioError(status: 401)),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.unauthorized,
          ),
        ),
      );
    });

    test('does not hide other errors', () async {
      await expectLater(
        guard(() async => throw StateError('a bug')),
        throwsStateError,
      );
    });
  });
}
