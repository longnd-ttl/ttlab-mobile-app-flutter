import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../controller/api_log_bubble_controller.dart';
import '../pages/api_log_page.dart';
import 'api_log_bubble_buttons.dart';
import 'popup_route_observer.dart';

/// Shows [child] with a draggable bug button on top that opens the API log.
/// Meant for `MaterialApp.builder`, which sits above the navigator, so
/// screens are pushed through [navigatorKey]. Hidden while [popupObserver]
/// sees a dialog or sheet open. On prod it shows [child] only.
class ApiLogBubble extends ConsumerStatefulWidget {
  const ApiLogBubble({
    super.key,
    required this.navigatorKey,
    required this.popupObserver,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final PopupRouteObserver popupObserver;
  final Widget child;

  @override
  ConsumerState<ApiLogBubble> createState() => _ApiLogBubbleState();
}

class _ApiLogBubbleState extends ConsumerState<ApiLogBubble> {
  static const _boxSize = ApiLogBubbleButtons.size;

  Offset? _position;
  var _logsOpen = false;

  Offset _clamp(Offset position) {
    final screen = MediaQuery.sizeOf(context);
    final padding = MediaQuery.paddingOf(context);
    // max() keeps the bounds valid on a screen smaller than the bubble, such
    // as the 0x0 size reported before the first real layout.
    return Offset(
      position.dx.clamp(0, max(0, screen.width - _boxSize)),
      position.dy.clamp(
        padding.top,
        max(padding.top, screen.height - padding.bottom - _boxSize),
      ),
    );
  }

  Offset _currentPosition() {
    final screen = MediaQuery.sizeOf(context);
    return _clamp(
      _position ?? Offset(screen.width - _boxSize - 16, screen.height * 0.6),
    );
  }

  // Adds to the stored position, not to the one of the last build: several
  // drag events can arrive before the next frame.
  void _drag(DragUpdateDetails details) =>
      setState(() => _position = _clamp(_currentPosition() + details.delta));

  Future<void> _openLogs() async {
    final navigator = widget.navigatorKey.currentState;
    if (_logsOpen || navigator == null) return;
    _logsOpen = true;
    await navigator.push(
      MaterialPageRoute<void>(builder: (_) => const ApiLogPage()),
    );
    _logsOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.environment.hasLogViewer) return widget.child;
    final visible = ref.watch(
      apiLogBubbleControllerProvider.select((state) => state.value ?? false),
    );
    // Always a Stack, so showing or hiding the bubble does not rebuild the
    // navigator and drop the focus of an open text field.
    return Stack(
      children: [
        widget.child,
        if (visible)
          ListenableBuilder(
            listenable: widget.popupObserver,
            builder: (context, _) => widget.popupObserver.hasPopup
                ? const SizedBox.shrink()
                : _buildBubble(),
          ),
      ],
    );
  }

  Widget _buildBubble() {
    final position = _currentPosition();
    return Stack(
      children: [
        Positioned(
          left: position.dx,
          top: position.dy,
          child: GestureDetector(
            onPanUpdate: _drag,
            child: ApiLogBubbleButtons(
              onOpen: _openLogs,
              onClose: ref.read(apiLogBubbleControllerProvider.notifier).hide,
            ),
          ),
        ),
      ],
    );
  }
}
