import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/network/log_viewer/api_log_entry.dart';
import '../widgets/api_log_text.dart';

// A dev-only tool: its strings are plain English on purpose and are not
// localized (see FEATURE.md).

class ApiLogDetailPage extends StatelessWidget {
  const ApiLogDetailPage({super.key, required this.entry});

  final ApiLogEntry entry;

  Future<void> _copyAll(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: apiLogFullText(entry)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied')));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${entry.method} ${entry.statusCode ?? 'ERR'}'),
          actions: [
            IconButton(
              tooltip: 'Copy all',
              icon: const Icon(Icons.copy_all_outlined),
              onPressed: () => _copyAll(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Request'),
              Tab(text: 'Response'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _LogText(apiLogOverviewText(entry)),
            _LogText(apiLogRequestText(entry)),
            _LogText(apiLogResponseText(entry)),
          ],
        ),
      ),
    );
  }
}

class _LogText extends StatelessWidget {
  const _LogText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: SelectableText(
        text,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(fontFamily: 'monospace'),
      ),
    );
  }
}
