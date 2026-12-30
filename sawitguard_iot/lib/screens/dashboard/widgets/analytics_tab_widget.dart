// lib/screens/dashboard/widgets/analytics_tab_widget.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/plantation_header.dart';
import '../../../data/models/device_model.dart';

/// Tab "Perangkat": kesehatan tiap node (baterai, sinyal, koneksi).
class AnalyticsTabWidget extends StatelessWidget {
  final List<DeviceModel> devices;

  const AnalyticsTabWidget({super.key, required this.devices});

  @override
  Widget build(BuildContext context) {
    final online = devices.where((d) => d.isOnline).length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        PageHeader(
          title: 'Perangkat',
          subtitle: '$online dari ${devices.length} online',
        ),
        const SizedBox(height: 16),
        for (final d in devices) _node(d),
      ],
    );
  }

  Widget _node(DeviceModel d) {
    final batteryColor = d.baterai > 50
        ? AppColors.batteryHigh
        : d.baterai > 20
        ? AppColors.batteryMid
        : AppColors.batteryLow;
    const muted = TextStyle(color: AppColors.textMuted, fontSize: 12);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  d.namaLokasi,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                d.isOnline ? 'Online' : 'Offline',
                style: TextStyle(
                  color: d.isOnline ? AppColors.safe : AppColors.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (d.baterai / 100).clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: AppColors.borderSubtle,
                    color: batteryColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text('${d.baterai}%', style: muted),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            d.sinyalRssi == null
                ? 'Sinyal belum ada'
                : 'Sinyal ${d.signalQuality.toLowerCase()} '
                      '(${d.sinyalRssi} dBm)',
            style: muted,
          ),
          Text(
            'Data terakhir: ${DateFormatter.toRelative(d.lastUpdated)}',
            style: muted,
          ),
        ],
      ),
    );
  }
}
