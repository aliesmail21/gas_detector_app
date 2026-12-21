import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';
import '../models/gas_alert.dart';
import '../models/history_point.dart';
import '../services/firebase_service.dart';
import '../services/stats_calculator.dart';
import '../widgets/gas_line_chart.dart';
import '../widgets/stat_card.dart';
import '../widgets/responsive_layout.dart';

class StatsScreen extends StatelessWidget {
  final FirebaseService firebaseService;

  const StatsScreen({super.key, required this.firebaseService});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<HistoryPoint>>(
      stream: firebaseService.historyStream(limit: 120),
      builder: (context, histSnap) {
        final history = histSnap.data ?? const <HistoryPoint>[];

        return StreamBuilder<List<GasAlert>>(
          stream: firebaseService.alertsStream(limit: 120),
          builder: (context, alertSnap) {
            final alerts = alertSnap.data ?? const <GasAlert>[];
            final stats = StatsCalculator.calculate(history, alerts);

            return StreamBuilder<int>(
              stream: firebaseService.thresholdStream(),
              builder: (context, threshSnap) {
                final threshold = threshSnap.data ?? 400;
                final recent = history.reversed.take(12).toList();

                return SafeArea(
                  child: ResponsiveContainer(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      children: [
                        const Text(
                          'Analytics & History',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Computed from cloud records (${history.length} samples)',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ResponsiveTileGrid(
                          children: [
                            StatCard(
                              title: 'Daily Average',
                              value: stats.dailyAverage.toStringAsFixed(0),
                              icon: Icons.today_rounded,
                              color: AppTheme.accentColor,
                            ),
                            StatCard(
                              title: 'Weekly Average',
                              value: stats.weeklyAverage.toStringAsFixed(0),
                              icon: Icons.date_range_rounded,
                              color: Colors.purpleAccent,
                            ),
                            StatCard(
                              title: 'Peak Reading',
                              value: stats.max.toString(),
                              icon: Icons.trending_up_rounded,
                              color: AppTheme.dangerColor,
                            ),
                            StatCard(
                              title: 'Lowest Reading',
                              value: stats.min.toString(),
                              icon: Icons.trending_down_rounded,
                              color: AppTheme.safeColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppTheme.warningColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _MiniMetric(
                                label: 'Total Alerts',
                                value: stats.totalAlerts.toString(),
                                color: AppTheme.dangerColor,
                              ),
                              Container(
                                width: 1,
                                height: 36,
                                color: Colors.white12,
                              ),
                              _MiniMetric(
                                label: 'Last 24h',
                                value: stats.alertsLast24h.toString(),
                                color: AppTheme.warningColor,
                              ),
                              Container(
                                width: 1,
                                height: 36,
                                color: Colors.white12,
                              ),
                              _MiniMetric(
                                label: 'Pending',
                                value: stats.unacknowledgedAlerts.toString(),
                                color: AppTheme.accentColor,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.06),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Gas Concentration Trend',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Limit: $threshold',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.dangerColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 220,
                                child: GasLineChart(
                                  points: history,
                                  threshold: threshold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Recent Cloud Readings',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (recent.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'No cloud history recorded yet.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ...recent.map((p) {
                            final color = p.gasValue >= threshold
                                ? AppTheme.dangerColor
                                : (p.gasValue >= threshold * 0.75
                                    ? AppTheme.warningColor
                                    : AppTheme.safeColor);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.surface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      Formatters.formatTimestamp(p.timestamp),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${p.gasValue}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                      color: color,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
        ),
      ],
    );
  }
}