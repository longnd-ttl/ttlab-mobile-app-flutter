import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/log_viewer/log_viewer_endpoint.dart';
import '../../../../core/network/log_viewer/log_viewer_providers.dart';

// A dev-only tool: its strings are plain English on purpose and are not
// localized (see FEATURE.md).

Future<void> showLogViewerDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const LogViewerDialog());

class LogViewerDialog extends ConsumerStatefulWidget {
  const LogViewerDialog({super.key});

  @override
  ConsumerState<LogViewerDialog> createState() => _LogViewerDialogState();
}

class _LogViewerDialogState extends ConsumerState<LogViewerDialog> {
  late final _input = TextEditingController(
    text: ref.read(logViewerEndpointControllerProvider).value?.toString(),
  );
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _input.text.trim();
    final endpoint = parseLogViewerEndpoint(text);
    if (text.isNotEmpty && endpoint == null) {
      setState(() => _error = 'Enter IP:port, e.g. 192.168.1.10:8080');
      return;
    }
    await _apply(endpoint);
  }

  Future<void> _apply(Uri? endpoint) async {
    await ref.read(logViewerEndpointControllerProvider.notifier).save(endpoint);
    if (!mounted) return;
    final result = ref.read(logViewerEndpointControllerProvider);
    if (result.hasError) {
      setState(() => _error = 'Could not save: ${result.error}');
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log Viewer'),
      content: TextField(
        controller: _input,
        autofocus: true,
        keyboardType: TextInputType.url,
        autocorrect: false,
        decoration: InputDecoration(
          labelText: 'Log Viewer address',
          hintText: '192.168.1.10:8080',
          helperText: 'Leave empty to stop sending logs',
          errorText: _error,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: () => _apply(null), child: const Text('Clear')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
