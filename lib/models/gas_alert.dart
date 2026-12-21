class GasAlert {
  final String id;
  final int gasValue;
  final int threshold;
  final String actionTaken;
  final bool acknowledged;
  final int timestamp;

  const GasAlert({
    required this.id,
    required this.gasValue,
    required this.threshold,
    required this.actionTaken,
    required this.acknowledged,
    required this.timestamp,
  });

  factory GasAlert.fromMap(String id, Map<dynamic, dynamic> map) {
    return GasAlert(
      id: id,
      gasValue: (map['gas_value'] as num?)?.toInt() ?? 0,
      threshold: (map['threshold'] as num?)?.toInt() ?? 0,
      actionTaken: (map['action_taken'] as String?) ?? 'Buzzer ON',
      acknowledged: (map['acknowledged'] as bool?) ?? false,
      timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
    );
  }
}