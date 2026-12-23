import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/gas_alert.dart';
import '../services/firebase_service.dart';
import '../widgets/alert_tile.dart';
import '../widgets/responsive_layout.dart';

enum _StatusFilter { all, pending, acked }

enum _TimeFilter { allTime, today, last7Days }

enum _SortOrder { newest, highestGas }

class AlertsScreen extends StatefulWidget {
  final FirebaseService firebaseService;

  const AlertsScreen({super.key, required this.firebaseService});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  _StatusFilter _statusFilter = _StatusFilter.all;
  _TimeFilter _timeFilter = _TimeFilter.allTime;
  _SortOrder _sortOrder = _SortOrder.newest;

  bool get _hasActiveFilters =>
      _statusFilter != _StatusFilter.all ||
      _timeFilter != _TimeFilter.allTime ||
      _sortOrder != _SortOrder.newest;

  void _resetFilters() {
    setState(() {
      _statusFilter = _StatusFilter.all;
      _timeFilter = _TimeFilter.allTime;
      _sortOrder = _SortOrder.newest;
    });
  }

  List<GasAlert> _applyFilters(List<GasAlert> allAlerts) {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    const daySeconds = 86400;
    const weekSeconds = 86400 * 7;

    final result = allAlerts.where((alert) {
      if (_statusFilter == _StatusFilter.pending && alert.acknowledged) {
        return false;
      }
      if (_statusFilter == _StatusFilter.acked && !alert.acknowledged) {
        return false;
      }

      if (_timeFilter == _TimeFilter.today) {
        if (alert.timestamp <= 0 ||
            (nowSeconds - alert.timestamp) > daySeconds) {
          return false;
        }
      } else if (_timeFilter == _TimeFilter.last7Days) {
        if (alert.timestamp <= 0 ||
            (nowSeconds - alert.timestamp) > weekSeconds) {
          return false;
        }
      }

      return true;
    }).toList();

    if (_sortOrder == _SortOrder.highestGas) {
      result.sort((a, b) => b.gasValue.compareTo(a.gasValue));
    } else {
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GasAlert>>(
      stream: widget.firebaseService.alertsStream(limit: 150),
      builder: (context, snapshot) {
        final allAlerts = snapshot.data ?? const <GasAlert>[];
        final pendingCount = allAlerts.where((a) => !a.acknowledged).length;
        final ackedCount = allAlerts.length - pendingCount;
        final filtered = _applyFilters(allAlerts);

        return SafeArea(
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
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
                              'Showing ${filtered.length} of ${allAlerts.length} alerts',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ],
                        ),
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('All (${allAlerts.length})'),
                        selected: _statusFilter == _StatusFilter.all,
                        onSelected: (_) =>
                            setState(() => _statusFilter = _StatusFilter.all),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Pending ($pendingCount)'),
                        selected: _statusFilter == _StatusFilter.pending,
                        onSelected: (_) => setState(
                            () => _statusFilter = _StatusFilter.pending),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text('Acked ($ackedCount)'),
                        selected: _statusFilter == _StatusFilter.acked,
                        onSelected: (_) =>
                            setState(() => _statusFilter = _StatusFilter.acked),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _CompactDropdown<_TimeFilter>(
                          icon: Icons.calendar_today_rounded,
                          value: _timeFilter,
                          items: const [
                            DropdownMenuItem(
                              value: _TimeFilter.allTime,
                              child: Text('All Time'),
                            ),
                            DropdownMenuItem(
                              value: _TimeFilter.today,
                              child: Text('Last 24h'),
                            ),
                            DropdownMenuItem(
                              value: _TimeFilter.last7Days,
                              child: Text('Last 7 Days'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _timeFilter = val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CompactDropdown<_SortOrder>(
                          icon: Icons.sort_rounded,
                          value: _sortOrder,
                          items: const [
                            DropdownMenuItem(
                              value: _SortOrder.newest,
                              child: Text('Newest First'),
                            ),
                            DropdownMenuItem(
                              value: _SortOrder.highestGas,
                              child: Text('Highest Gas'),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _sortOrder = val);
                            }
                          },
                        ),
                      ),
                      if (_hasActiveFilters) ...[
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Reset filters',
                          onPressed: _resetFilters,
                          icon: const Icon(Icons.close_rounded, size: 20),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.surface,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.filter_list_off_rounded,
                                size: 48,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No alerts match your filters',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_hasActiveFilters) ...[
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: _resetFilters,
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 18),
                                  label: const Text('Clear Filters'),
                                ),
                              ],
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final alert = filtered[index];
                            return AlertTile(
                              alert: alert,
                              onAcknowledge: () {
                                widget.firebaseService
                                    .acknowledgeAlert(alert.id);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CompactDropdown<T> extends StatelessWidget {
  final IconData icon;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _CompactDropdown({
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          style: const TextStyle(fontSize: 12.5, color: Colors.white),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          items: items,
          onChanged: onChanged,
          selectedItemBuilder: (context) {
            return items.map((item) {
              return Row(
                children: [
                  Icon(icon, size: 14, color: AppTheme.accentColor),
                  const SizedBox(width: 6),
                  Expanded(
                    child: DefaultTextStyle(
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                      overflow: TextOverflow.ellipsis,
                      child: item.child,
                    ),
                  ),
                ],
              );
            }).toList();
          },
        ),
      ),
    );
  }
}