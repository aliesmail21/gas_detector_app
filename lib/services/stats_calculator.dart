import '../models/gas_alert.dart';
import '../models/history_point.dart';

class GasStats {
  final double average;
  final double dailyAverage;
  final double weeklyAverage;
  final int min;
  final int max;
  final int totalAlerts;
  final int unacknowledgedAlerts;
  final int alertsLast24h;

  const GasStats({
    required this.average,
    required this.dailyAverage,
    required this.weeklyAverage,
    required this.min,
    required this.max,
    required this.totalAlerts,
    required this.unacknowledgedAlerts,
    required this.alertsLast24h,
  });

  factory GasStats.empty() {
    return const GasStats(
      average: 0,
      dailyAverage: 0,
      weeklyAverage: 0,
      min: 0,
      max: 0,
      totalAlerts: 0,
      unacknowledgedAlerts: 0,
      alertsLast24h: 0,
    );
  }
}

class StatsCalculator {
  StatsCalculator._();

  static GasStats calculate(
    List<HistoryPoint> history,
    List<GasAlert> alerts,
  ) {
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    const daySeconds = 86400;
    const weekSeconds = 86400 * 7;

    double average = 0;
    double dailyAverage = 0;
    double weeklyAverage = 0;
    int minVal = 0;
    int maxVal = 0;

    if (history.isNotEmpty) {
      int sum = 0;
      minVal = history.first.gasValue;
      maxVal = history.first.gasValue;

      int daySum = 0;
      int dayCount = 0;
      int weekSum = 0;
      int weekCount = 0;

      for (final point in history) {
        final val = point.gasValue;
        sum += val;
        if (val < minVal) minVal = val;
        if (val > maxVal) maxVal = val;

        final age = nowSeconds - point.timestamp;
        if (point.timestamp > 0 && age <= daySeconds) {
          daySum += val;
          dayCount++;
        }
        if (point.timestamp > 0 && age <= weekSeconds) {
          weekSum += val;
          weekCount++;
        }
      }

      average = sum / history.length;
      dailyAverage = dayCount > 0 ? daySum / dayCount : average;
      weeklyAverage = weekCount > 0 ? weekSum / weekCount : average;
    }

    int unacked = 0;
    int last24h = 0;

    for (final alert in alerts) {
      if (!alert.acknowledged) unacked++;
      if (alert.timestamp > 0 && (nowSeconds - alert.timestamp) <= daySeconds) {
        last24h++;
      }
    }

    return GasStats(
      average: average,
      dailyAverage: dailyAverage,
      weeklyAverage: weeklyAverage,
      min: minVal,
      max: maxVal,
      totalAlerts: alerts.length,
      unacknowledgedAlerts: unacked,
      alertsLast24h: last24h,
    );
  }
}