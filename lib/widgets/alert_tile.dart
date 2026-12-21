import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/gas_alert.dart';

class AlertTile extends StatelessWidget {
  final GasAlert alert;
  final VoidCallback onAcknowledge;

  const AlertTile({
    super.key,
    required this.alert,
    required this.onAcknowledge,
  });

  @override
  Widget build(BuildContext context) {
    final isAcked = alert.acknowledged;
    final accent = isAcked ? Colors.grey : AppTheme.dangerColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.15),
          child: Icon(
            isAcked ? Icons.check_circle_outline : Icons.warning_amber_rounded,
            color: accent,
          ),
        ),
        title: Text(
          'Gas: ${alert.gasValue} (Limit: ${alert.threshold})',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${alert.actionTaken}\n${Formatters.formatTimestamp(alert.timestamp)}',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          ),
        ),
        isThreeLine: true,
        trailing: isAcked
            ? const Chip(
                label: Text('Acked', style: TextStyle(fontSize: 11)),
                visualDensity: VisualDensity.compact,
              )
            : TextButton(
                onPressed: onAcknowledge,
                child: const Text('Acknowledge'),
              ),
      ),
    );
  }
}