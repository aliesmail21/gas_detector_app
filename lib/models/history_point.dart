class HistoryPoint {
  final String id;
  final int gasValue;
  final int timestamp;

  const HistoryPoint({
    required this.id,
    required this.gasValue,
    required this.timestamp,
  });

  factory HistoryPoint.fromMap(String id, Map<dynamic, dynamic> map) {
    return HistoryPoint(
      id: id,
      gasValue: (map['gas_value'] as num?)?.toInt() ?? 0,
      timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}