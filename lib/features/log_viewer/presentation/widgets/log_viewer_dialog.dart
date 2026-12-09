import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/log_viewer/log_viewer_endpoint.dart';
import '../../../../core/network/log_viewer/log_viewer_providers.dart';

// A dev-only tool: its strings are plain English on purpose and are not
// localized (see FEATURE.md).

Future<void> showLogViewerDialog(BuildContext context) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => const LogViewerDialog(),
);

class LogViewerDialog extends ConsumerWidget {
  const LogViewerDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final endpoint = ref.watch(logViewerEndpointControllerProvider);
    // The field must not start empty while the saved address is loading:
    // saving an empty field turns sending logs off.
    if (endpoint.isLoading && !endpoint.hasValue) {
      return const _LoadingDialog();
    }
    return _EndpointForm(savedEndpoint: endpoint.value);
  }
}

class _LoadingDialog extends StatelessWidget {
  const _LoadingDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log Viewer'),
      content: const Center(
        heightFactor: 1,
        child: CircularProgressIndicator(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _EndpointForm extends ConsumerStatefulWidget {
  const _EndpointForm({required this.savedEndpoint});

  final Uri? savedEndpoint;

  @override
  ConsumerState<_EndpointForm> createState() => _EndpointFormState();
}

class _EndpointFormState extends ConsumerState<_EndpointForm> {
  late final _input = TextEditingController(
    text: widget.savedEndpoint?.toString(),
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
