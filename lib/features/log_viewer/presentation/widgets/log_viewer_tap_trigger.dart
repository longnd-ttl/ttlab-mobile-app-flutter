import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import 'log_viewer_dialog.dart';

/// Opens the Log Viewer dialog after [child] is tapped 10 times in a row.
/// On prod it shows [child] only.
class LogViewerTapTrigger extends StatefulWidget {
  const LogViewerTapTrigger({super.key, required this.child});

  final Widget child;

  @override
  State<LogViewerTapTrigger> createState() => _LogViewerTapTriggerState();
}

class _LogViewerTapTriggerState extends State<LogViewerTapTrigger> {
  static const _requiredTaps = 10;
  static const _maxGapBetweenTaps = Duration(seconds: 2);

  var _taps = 0;
  DateTime? _lastTapAt;

  void _onTap() {
    final now = DateTime.now();
    final lastTapAt = _lastTapAt;
    final inSequence =
        lastTapAt != null && now.difference(lastTapAt) <= _maxGapBetweenTaps;
    _taps = inSequence ? _taps + 1 : 1;
    _lastTapAt = now;
    if (_taps < _requiredTaps) return;
    _taps = 0;
    showLogViewerDialog(context);
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.environment.hasLogViewer) return widget.child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onTap,
      child: widget.child,
    );
  }
}
