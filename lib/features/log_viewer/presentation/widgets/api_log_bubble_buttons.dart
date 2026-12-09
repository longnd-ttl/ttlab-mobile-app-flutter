import 'package:flutter/material.dart';

/// The bug button that opens the API log, with a small close button on its
/// top-right corner. Takes a [size] x [size] square.
class ApiLogBubbleButtons extends StatelessWidget {
  const ApiLogBubbleButtons({
    super.key,
    required this.onOpen,
    required this.onClose,
  });

  static const _bubbleSize = 48.0;
  static const _closeSize = 22.0;
  static const size = _bubbleSize + _closeSize / 2;

  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Material(
              color: colors.primary,
              shape: const CircleBorder(),
              elevation: 6,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onOpen,
                child: SizedBox.square(
                  dimension: _bubbleSize,
                  child: Icon(Icons.bug_report, color: colors.onPrimary),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Material(
              color: colors.error,
              shape: const CircleBorder(),
              elevation: 6,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onClose,
                child: SizedBox.square(
                  dimension: _closeSize,
                  child: Icon(Icons.close, size: 14, color: colors.onError),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
