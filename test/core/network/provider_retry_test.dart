import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/api_exception.dart';
import 'package:tllab_mobile_app_flutter/core/network/provider_retry.dart';

void main() {
  const transient = ApiException(type: ApiErrorType.noConnection);

  test('waits 1 s, 2 s then 4 s between retries of a transient error', () {
    final delays = [0, 1, 2].map((count) => providerRetry(count, transient));

    expect(delays, const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ]);
  });

  test('stops after the third retry', () {
    expect(providerRetry(3, transient), isNull);
  });

  test('does not retry an error that is not transient', () {
    const notFound = ApiException(
      type: ApiErrorType.badResponse,
      statusCode: 404,
    );

    expect(providerRetry(0, notFound), isNull);
  });

  test('does not retry an error that is not an ApiException', () {
    expect(providerRetry(0, StateError('bug')), isNull);
  });
}
