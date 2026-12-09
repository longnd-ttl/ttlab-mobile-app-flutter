import 'package:flutter/material.dart';

import '../../../../core/network/log_viewer/api_log_entry.dart';

class ApiLogStatusBadge extends StatelessWidget {
  const ApiLogStatusBadge({super.key, required this.entry});

  final ApiLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = entry.isError ? colors.error : colors.primary;
    final foreground = entry.isError ? colors.onError : colors.onPrimary;
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '${entry.statusCode ?? 'ERR'}',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}
