import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/gas_alert.dart';
import '../services/firebase_service.dart';
import '../widgets/alert_tile.dart';

enum _AlertFilter { all, pending, acked }

class AlertsScreen extends StatefulWidget {
  final FirebaseService firebaseService;

  const AlertsScreen({super.key, required this.firebaseService});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _AlertFilter _filter = _AlertFilter.all;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GasAlert>>(
      stream: widget.firebaseService.alertsStream(limit: 100),
      builder: (context, snapshot) {
        final allAlerts = snapshot.data ?? const <GasAlert>[];
        final pendingCount = allAlerts.where((a) => !a.acknowledged).length;

        final filtered = allAlerts.where((alert) {
          switch (_filter) {
            case _AlertFilter.pending:
              return !alert.acknowledged;
            case _AlertFilter.acked:
              return alert.acknowledged;
            case _AlertFilter.all:
              return true;
          }
        }).toList();

        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Alert Log',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$pendingCount pending • ${allAlerts.length} total',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                    if (pendingCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.dangerColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$pendingCount NEW',
                          style: const TextStyle(
                            color: AppTheme.dangerColor,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('All'),
                      selected: _filter == _AlertFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _AlertFilter.all),
                    ),
                    ChoiceChip(
                      label: const Text('Pending'),
                      selected: _filter == _AlertFilter.pending,
                      onSelected: (_) =>
                          setState(() => _filter = _AlertFilter.pending),
                    ),
                    ChoiceChip(
                      label: const Text('Acknowledged'),
                      selected: _filter == _AlertFilter.acked,
                      onSelected: (_) =>
                          setState(() => _filter = _AlertFilter.acked),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              size: 54,
                              color: AppTheme.safeColor.withValues(alpha: 0.7),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No alerts in this view',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'System events will appear here automatically.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final alert = filtered[index];
                          return AlertTile(
                            alert: alert,
                            onAcknowledge: () {
                              widget.firebaseService.acknowledgeAlert(alert.id);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}