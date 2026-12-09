import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/log_viewer/api_log_entry.dart';
import '../../../../core/network/log_viewer/api_log_providers.dart';
import '../widgets/api_log_status_badge.dart';
import 'api_log_detail_page.dart';

// A dev-only tool: its strings are plain English on purpose and are not
// localized (see FEATURE.md).

class ApiLogPage extends ConsumerWidget {
  const ApiLogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(apiLogControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('API logs (${entries.length})'),
        actions: [
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: entries.isEmpty
                ? null
                : ref.read(apiLogControllerProvider.notifier).clear,
          ),
        ],
      ),
      body: entries.isEmpty
          ? const Center(child: Text('No API calls yet'))
          : ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, index) => _ApiLogTile(entry: entries[index]),
            ),
    );
  }
}

class _ApiLogTile extends StatelessWidget {
  const _ApiLogTile({required this.entry});

  final ApiLogEntry entry;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: ApiLogStatusBadge(entry: entry),
      title: Text(
        '${entry.method} ${entry.uri.path}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${entry.startedAtLabel} · ${entry.duration.inMilliseconds} ms'
        ' · ${entry.uri.host}',
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ApiLogDetailPage(entry: entry)),
      ),
    );
  }
}
