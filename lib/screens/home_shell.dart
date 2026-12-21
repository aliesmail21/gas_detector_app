import 'dart:async';
import 'package:flutter/material.dart';
import '../models/gas_alert.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';
import 'alerts_screen.dart';
import 'control_screen.dart';
import 'dashboard_screen.dart';
import 'stats_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final FirebaseService _firebaseService = FirebaseService();
  final Set<String> _seenAlertIds = {};
  StreamSubscription<List<GasAlert>>? _alertsSub;
  bool _initialLoadDone = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _alertsSub = _firebaseService.alertsStream(limit: 20).listen((alerts) {
      if (!_initialLoadDone) {
        for (final alert in alerts) {
          _seenAlertIds.add(alert.id);
        }
        _initialLoadDone = true;
        return;
      }

      for (final alert in alerts) {
        if (!_seenAlertIds.contains(alert.id)) {
          _seenAlertIds.add(alert.id);
          if (!alert.acknowledged) {
            NotificationService.instance.showGasAlert(
              id: alert.id.hashCode & 0x7fffffff,
              gasValue: alert.gasValue,
              threshold: alert.threshold,
              actionTaken: alert.actionTaken,
            );
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _alertsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(firebaseService: _firebaseService),
      ControlScreen(firebaseService: _firebaseService),
      StatsScreen(firebaseService: _firebaseService),
      AlertsScreen(firebaseService: _firebaseService),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: StreamBuilder<List<GasAlert>>(
        stream: _firebaseService.alertsStream(limit: 50),
        builder: (context, snapshot) {
          final alerts = snapshot.data ?? const <GasAlert>[];
          final pendingCount = alerts.where((a) => !a.acknowledged).length;

          return NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.radar_outlined),
                selectedIcon: Icon(Icons.radar_rounded),
                label: 'Live',
              ),
              const NavigationDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune_rounded),
                label: 'Control',
              ),
              const NavigationDestination(
                icon: Icon(Icons.show_chart_outlined),
                selectedIcon: Icon(Icons.show_chart_rounded),
                label: 'Stats',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.notifications_rounded),
                ),
                label: 'Alerts',
              ),
            ],
          );
        },
      ),
    );
  }
}