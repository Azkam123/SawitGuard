// lib/screens/dashboard/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/pill_nav_bar.dart';
import '../../providers/device_provider.dart';
import '../alert/alert_screen.dart';
import '../history/history_screen.dart';
import 'widgets/analytics_tab_widget.dart';
import 'widgets/perimeter_tab_widget.dart';
import 'widgets/settings_tab_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tab = 0;
  bool _alertShowing = false;

  /// Buka layar alarm otomatis saat ada intrusi
  void _openAlertIfNeeded(DeviceProvider provider) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final device = provider.activeAlertDevice;
      if (!mounted || _alertShowing || device == null) return;
      if (!provider.isAlarmActive) return;

      _alertShowing = true;
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => AlertScreen(device: device),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 250),
        ),
      ).then((_) => _alertShowing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeviceProvider>();
    final devices = provider.devices;
    _openAlertIfNeeded(provider);

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          PerimeterTabWidget(devices: devices),
          const HistoryScreen(isEmbedded: true),
          AnalyticsTabWidget(devices: devices),
          const SettingsTabWidget(),
        ],
      ),
      bottomNavigationBar: PillNavBar(
        index: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: [
          PillNavItem(
            Icons.shield_outlined,
            'Perimeter',
            badge: provider.intrusionCount,
          ),
          const PillNavItem(Icons.history, 'Riwayat'),
          const PillNavItem(Icons.sensors, 'Perangkat'),
          const PillNavItem(Icons.person_outline, 'Akun'),
        ],
      ),
    );
  }
}
