class LiveReading {
  final int gasValue;
  final String status;
  final bool buzzerOn;
  final int lastUpdated;

  const LiveReading({
    required this.gasValue,
    required this.status,
    required this.buzzerOn,
    required this.lastUpdated,
  });

  bool get isDanger => status.toUpperCase() == 'DANGER';

  factory LiveReading.fromMap(Map<dynamic, dynamic> map) {
    return LiveReading(
      gasValue: (map['gas_value'] as num?)?.toInt() ?? 0,
      status: (map['status'] as String?) ?? 'SAFE',
      buzzerOn: (map['buzzer_on'] as bool?) ?? false,
      lastUpdated: (map['last_updated'] as num?)?.toInt() ?? 0,
    );
  }

  factory LiveReading.empty() {
    return const LiveReading(
      gasValue: 0,
      status: 'SAFE',
      buzzerOn: false,
      lastUpdated: 0,
    );
  }
}