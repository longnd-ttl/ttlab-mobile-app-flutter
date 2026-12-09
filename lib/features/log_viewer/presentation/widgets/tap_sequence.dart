enum TapAction { none, showApiLogBubble, openEndpointDialog }

/// Counts taps in a row on the dev tools trigger and says what each tap opens.
class TapSequence {
  static const bubbleTaps = 10;
  static const endpointDialogTaps = 15;
  static const maxGapBetweenTaps = Duration(seconds: 2);

  var _taps = 0;
  DateTime? _lastTapAt;

  TapAction tap(DateTime now) {
    final lastTapAt = _lastTapAt;
    final inSequence =
        lastTapAt != null && now.difference(lastTapAt) <= maxGapBetweenTaps;
    _taps = inSequence ? _taps + 1 : 1;
    _lastTapAt = now;
    if (_taps == bubbleTaps) return TapAction.showApiLogBubble;
    if (_taps < endpointDialogTaps) return TapAction.none;
    _taps = 0;
    return TapAction.openEndpointDialog;
  }
}
