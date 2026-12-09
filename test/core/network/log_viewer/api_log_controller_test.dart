import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/api_log_entry.dart';
import 'package:tllab_mobile_app_flutter/core/network/log_viewer/api_log_providers.dart';

ApiLogEntry entryFor(String path, {DateTime? startedAt, int? status = 200}) =>
    ApiLogEntry(
      method: 'GET',
      uri: Uri.parse('https://api.test$path'),
      startedAt: startedAt ?? DateTime(2026, 1, 1, 9),
      duration: const Duration(milliseconds: 120),
      statusCode: status,
      requestHeaders: const {},
      requestBody: null,
      responseBody: null,
      errorMessage: null,
    );

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  ApiLogController controller() =>
      container.read(apiLogControllerProvider.notifier);

  List<String> paths() =>
      container.read(apiLogControllerProvider).map((e) => e.uri.path).toList();

  group('R15 - entry content', () {
    test('lists the newest call first', () {
      controller()
        ..add(entryFor('/first'))
        ..add(entryFor('/second'));

      expect(paths(), ['/second', '/first']);
    });

    test('formats the start time as HH:mm:ss.SSS in device time', () {
      final entry = entryFor(
        '/me',
        startedAt: DateTime(2026, 1, 1, 9, 5, 7, 42),
      );

      expect(entry.startedAtLabel, '09:05:07.042');
    });

    test('treats a 4xx or 5xx status as an error', () {
      expect(entryFor('/a', status: 399).isError, isFalse);
      expect(entryFor('/a', status: 400).isError, isTrue);
      expect(entryFor('/a', status: 500).isError, isTrue);
    });
  });

  group('R16 - clear', () {
    test('removes every entry', () {
      controller()
        ..add(entryFor('/first'))
        ..add(entryFor('/second'))
        ..clear();

      expect(paths(), isEmpty);
    });
  });

  group('R17 - memory limit', () {
    test('keeps only the $maxApiLogEntries newest entries', () {
      for (var i = 0; i <= maxApiLogEntries; i++) {
        controller().add(entryFor('/$i'));
      }

      expect(paths(), hasLength(maxApiLogEntries));
      expect(paths().first, '/$maxApiLogEntries');
      expect(paths().last, '/1');
    });
  });
}
