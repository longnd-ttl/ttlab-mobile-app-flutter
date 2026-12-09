import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tllab_mobile_app_flutter/core/network/auth/token_storage.dart';

import '../../../fixtures/network_fixtures.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage secure;
  late SecureTokenStorage storage;
  String? stored;

  setUp(() {
    secure = MockFlutterSecureStorage();
    storage = SecureTokenStorage(secure);
    stored = null;
    when(
      () => secure.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((invocation) async {
      stored = invocation.namedArguments[#value] as String?;
    });
    when(() => secure.read(key: any(named: 'key')))
        .thenAnswer((_) async => stored);
    when(() => secure.delete(key: any(named: 'key'))).thenAnswer((_) async {
      stored = null;
    });
  });

  test('reads back the tokens it saved', () async {
    await storage.save(tokensFor('access-1'));

    expect(await storage.read(), tokensFor('access-1'));
  });

  test('returns null when nothing was saved', () async {
    expect(await storage.read(), isNull);
  });

  test('returns null after clear', () async {
    await storage.save(tokensFor('access-1'));

    await storage.clear();

    expect(await storage.read(), isNull);
  });
}
