class DbPaths {
  DbPaths._();

  static const String live = 'device/live';
  static const String control = 'device/control';
  static const String settings = 'device/settings';
  static const String history = 'device/history';
  static const String alerts = 'device/alerts';

  static const String buzzerMuted = 'device/control/buzzer_muted';
  static const String autoMode = 'device/control/auto_mode';
  static const String manualBuzzer = 'device/control/manual_buzzer';
  static const String gasThreshold = 'device/settings/gas_threshold';

  static String alertAcknowledged(String alertId) =>
      'device/alerts/$alertId/acknowledged';
}