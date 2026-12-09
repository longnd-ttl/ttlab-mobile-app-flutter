import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../controller/api_log_bubble_controller.dart';
import 'log_viewer_dialog.dart';
import 'tap_sequence.dart';

/// Shows the API log bubble after [child] is tapped 10 times in a row, and
/// opens the Log Viewer dialog at 15. On prod it shows [child] only.
class LogViewerTapTrigger extends ConsumerStatefulWidget {
  const LogViewerTapTrigger({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LogViewerTapTrigger> createState() =>
      _LogViewerTapTriggerState();
}

class _LogViewerTapTriggerState extends ConsumerState<LogViewerTapTrigger> {
  final _sequence = TapSequence();

  void _onTap() {
    switch (_sequence.tap(DateTime.now())) {
      case TapAction.none:
        return;
      case TapAction.showApiLogBubble:
        ref.read(apiLogBubbleControllerProvider.notifier).show();
      case TapAction.openEndpointDialog:
        showLogViewerDialog(context);
    }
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
