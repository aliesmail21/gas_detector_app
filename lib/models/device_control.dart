class DeviceControl {
  final bool buzzerMuted;
  final bool autoMode;
  final bool manualBuzzer;

  const DeviceControl({
    required this.buzzerMuted,
    required this.autoMode,
    required this.manualBuzzer,
  });

  factory DeviceControl.fromMap(Map<dynamic, dynamic> map) {
    return DeviceControl(
      buzzerMuted: (map['buzzer_muted'] as bool?) ?? false,
      autoMode: (map['auto_mode'] as bool?) ?? true,
      manualBuzzer: (map['manual_buzzer'] as bool?) ?? false,
    );
  }

  factory DeviceControl.defaults() {
    return const DeviceControl(
      buzzerMuted: false,
      autoMode: true,
      manualBuzzer: false,
    );
  }
}