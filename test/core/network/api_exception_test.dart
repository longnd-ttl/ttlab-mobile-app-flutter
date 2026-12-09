import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_error_detail.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_exception.dart';

import '../../fixtures/network_fixtures.dart';

DioException dioError(DioExceptionType type, {int? status, Object? body}) {
  final request = RequestOptions(path: '/orders');
  return DioException(
    requestOptions: request,
    type: type,
    response: status == null
        ? null
        : Response(requestOptions: request, statusCode: status, data: body),
  );
}

void main() {
  group('fromDio', () {
    const typeCases = {
      DioExceptionType.connectionTimeout: ApiErrorType.timeout,
      DioExceptionType.sendTimeout: ApiErrorType.timeout,
      DioExceptionType.receiveTimeout: ApiErrorType.receiveTimeout,
      DioExceptionType.connectionError: ApiErrorType.noConnection,
      DioExceptionType.cancel: ApiErrorType.cancelled,
      DioExceptionType.badCertificate: ApiErrorType.unknown,
      DioExceptionType.transformTimeout: ApiErrorType.unknown,
      DioExceptionType.unknown: ApiErrorType.unknown,
    };
    for (final MapEntry(key: dioType, value: expected) in typeCases.entries) {
      test('maps ${dioType.name} to ${expected.name}', () {
        final result = ApiException.fromDio(dioError(dioType));

        expect(result.type, expected);
      });
    }

    test('reads code, message and error details from the server body', () {
      final result = ApiException.fromDio(
        dioError(
          DioExceptionType.badResponse,
          status: 400,
          body: notEnoughPointsBody,
        ),
      );

      expect(result.type, ApiErrorType.badResponse);
      expect(result.statusCode, 400);
      expect(result.code, 400);
      expect(result.message, 'Bad Request');
      expect(result.errors, const [
        ApiErrorDetail(
          key: 'point',
          errorCode: 1001,
          message: 'Not enough points',
          errorKey: 'point.error.point.notEnoughPoints',
        ),
      ]);
    });

    test('keeps a plain text body as the message', () {
      final result = ApiException.fromDio(
        dioError(
          DioExceptionType.badResponse,
          status: 401,
          body: 'Unauthorized',
        ),
      );

      expect(result.statusCode, 401);
      expect(result.message, 'Unauthorized');
      expect(result.errors, isEmpty);
    });

    test('returns no details when the body is empty', () {
      final result = ApiException.fromDio(
        dioError(DioExceptionType.badResponse, status: 502),
      );

      expect(result.statusCode, 502);
      expect(result.errors, isEmpty);
    });

    test('drops error fields of an unexpected type instead of throwing', () {
      final result = ApiException.fromDio(
        dioError(
          DioExceptionType.badResponse,
          status: 422,
          body: {
            'code': '422',
            'errors': [
              'not an object',
              {'key': 7, 'errorCode': '1002', 'errorKey': 'user.error.invalid'},
            ],
          },
        ),
      );

      expect(result.code, isNull);
      expect(result.errors, const [
        ApiErrorDetail(errorCode: 1002, errorKey: 'user.error.invalid'),
      ]);
    });
  });

  group('cause', () {
    for (final dioType in [
      DioExceptionType.badCertificate,
      DioExceptionType.transformTimeout,
      DioExceptionType.unknown,
    ]) {
      test('keeps the underlying error of ${dioType.name}', () {
        const underlying = FormatException('Unexpected character');

        final result = ApiException.fromDio(
          DioException(
            requestOptions: RequestOptions(path: '/orders'),
            type: dioType,
            error: underlying,
          ),
        );

        expect(result.cause, same(underlying));
      });
    }

    test('names the type of the cause in toString', () {
      final result = ApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/orders'),
          error: const FormatException('Unexpected character'),
        ),
      );

      expect(result.toString(), contains('cause: FormatException'));
    });

    test('is null when the server answered', () {
      final result = ApiException.fromDio(
        dioError(DioExceptionType.badResponse, status: 500),
      );

      expect(result.cause, isNull);
      expect(result.toString(), isNot(contains('cause')));
    });
  });

  group('isTransient', () {
    const cases = [
      (ApiErrorType.timeout, null, true),
      (ApiErrorType.receiveTimeout, null, true),
      (ApiErrorType.noConnection, null, true),
      (ApiErrorType.badResponse, 500, true),
      (ApiErrorType.badResponse, 503, true),
      (ApiErrorType.badResponse, 404, false),
      (ApiErrorType.badResponse, 401, false),
      (ApiErrorType.cancelled, null, false),
      (ApiErrorType.unknown, null, false),
    ];
    for (final (type, status, expected) in cases) {
      test('is $expected for ${type.name} with status $status', () {
        final error = ApiException(type: type, statusCode: status);

        expect(error.isTransient, expected);
      });
    }
  });

  group('hasErrorKey', () {
    const error = ApiException(
      type: ApiErrorType.badResponse,
      errors: [ApiErrorDetail(errorKey: 'auth.error.expiredCode')],
    );

    test('is true when one of the details carries the key', () {
      expect(error.hasErrorKey('auth.error.expiredCode'), isTrue);
    });

    test('is false when no detail carries the key', () {
      expect(error.hasErrorKey('auth.error.invalidLoginCode'), isFalse);
    });
  });
}
