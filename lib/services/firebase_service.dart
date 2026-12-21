import 'package:firebase_database/firebase_database.dart';
import '../core/constants/db_paths.dart';
import '../models/device_control.dart';
import '../models/gas_alert.dart';
import '../models/history_point.dart';
import '../models/live_reading.dart';

class FirebaseService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  Stream<LiveReading> liveReadingStream() {
    return _db.child(DbPaths.live).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is Map) {
        return LiveReading.fromMap(value);
      }
      return LiveReading.empty();
    });
  }

  Stream<DeviceControl> controlStream() {
    return _db.child(DbPaths.control).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is Map) {
        return DeviceControl.fromMap(value);
      }
      return DeviceControl.defaults();
    });
  }

  Stream<int> thresholdStream() {
    return _db.child(DbPaths.gasThreshold).onValue.map((event) {
      final value = event.snapshot.value;
      if (value is num) {
        return value.toInt();
      }
      return 400;
    });
  }

  Stream<List<HistoryPoint>> historyStream({int limit = 100}) {
    return _db
        .child(DbPaths.history)
        .orderByChild('timestamp')
        .limitToLast(limit)
        .onValue
        .map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <HistoryPoint>[];

      final points = <HistoryPoint>[];
      value.forEach((key, data) {
        if (data is Map) {
          points.add(HistoryPoint.fromMap(key.toString(), data));
        }
      });

      points.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return points;
    });
  }

  Stream<List<GasAlert>> alertsStream({int limit = 100}) {
    return _db
        .child(DbPaths.alerts)
        .orderByChild('timestamp')
        .limitToLast(limit)
        .onValue
        .map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <GasAlert>[];

      final alerts = <GasAlert>[];
      value.forEach((key, data) {
        if (data is Map) {
          alerts.add(GasAlert.fromMap(key.toString(), data));
        }
      });

      alerts.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return alerts;
    });
  }

  Future<void> setBuzzerMuted(bool value) {
    return _db.child(DbPaths.buzzerMuted).set(value);
  }

  Future<void> setAutoMode(bool value) {
    return _db.child(DbPaths.autoMode).set(value);
  }

  Future<void> setManualBuzzer(bool value) {
    return _db.child(DbPaths.manualBuzzer).set(value);
  }

  Future<void> setGasThreshold(int value) {
    return _db.child(DbPaths.gasThreshold).set(value);
  }

  Future<void> acknowledgeAlert(String alertId) {
    return _db.child(DbPaths.alertAcknowledged(alertId)).set(true);
  }
}