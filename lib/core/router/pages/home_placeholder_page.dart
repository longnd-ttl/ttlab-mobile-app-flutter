import 'package:flutter/material.dart';

import '../../../features/log_viewer/presentation/widgets/log_viewer_tap_trigger.dart';

/// Stands in for the home screen until a project builds its own.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: LogViewerTapTrigger(child: FlutterLogo(size: 96))),
  );
}
