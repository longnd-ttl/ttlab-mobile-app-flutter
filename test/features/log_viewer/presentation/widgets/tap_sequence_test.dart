import 'package:flutter_test/flutter_test.dart';
import 'package:tllab_mobile_app_flutter/features/log_viewer/presentation/widgets/tap_sequence.dart';

void main() {
  final start = DateTime(2026, 1, 1, 9);
  late TapSequence sequence;

  setUp(() => sequence = TapSequence());

  List<TapAction> tapTimes(
    int count, {
    Duration gap = const Duration(milliseconds: 300),
  }) => [for (var i = 0; i < count; i++) sequence.tap(start.add(gap * i))];

  group('R11 - tap counting', () {
    test('shows the bubble on the 10th tap in a row', () {
      final actions = tapTimes(10);

      expect(actions.take(9), everyElement(TapAction.none));
      expect(actions.last, TapAction.showApiLogBubble);
    });

    test('opens the endpoint dialog on the 15th tap in a row', () {
      final actions = tapTimes(15);

      expect(actions.skip(10).take(4), everyElement(TapAction.none));
      expect(actions.last, TapAction.openEndpointDialog);
    });

    test('keeps counting when two taps are exactly 2 s apart', () {
      final actions = tapTimes(10, gap: const Duration(seconds: 2));

      expect(actions.last, TapAction.showApiLogBubble);
    });

    test('restarts the count when two taps are more than 2 s apart', () {
      for (var i = 0; i < 9; i++) {
        sequence.tap(start.add(Duration(milliseconds: 300 * i)));
      }
      final late = start.add(const Duration(seconds: 10));

      expect(sequence.tap(late), TapAction.none);
      final actions = [
        for (var i = 1; i < 10; i++)
          sequence.tap(late.add(Duration(milliseconds: 300 * i))),
      ];
      expect(actions.last, TapAction.showApiLogBubble);
    });

    test('restarts the count after the 15th tap', () {
      final actions = tapTimes(25);

      expect(actions[24], TapAction.showApiLogBubble);
      expect(
        actions.where((a) => a == TapAction.openEndpointDialog),
        hasLength(1),
      );
    });
  });
}
