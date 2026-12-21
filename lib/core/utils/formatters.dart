import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static String formatTimestamp(int epochSeconds) {
    if (epochSeconds <= 0) return '--';
    final date = DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
    return DateFormat('dd MMM, hh:mm:ss a').format(date);
  }

  static String formatShortTime(int epochSeconds) {
    if (epochSeconds <= 0) return '--';
    final date = DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
    return DateFormat('HH:mm').format(date);
  }

  static bool isDeviceOnline(int lastUpdatedSeconds, {int maxGapSeconds = 15}) {
    if (lastUpdatedSeconds <= 0) return false;
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return (nowSeconds - lastUpdatedSeconds).abs() <= maxGapSeconds;
  }
}