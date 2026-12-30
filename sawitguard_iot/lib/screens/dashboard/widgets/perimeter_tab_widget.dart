// lib/screens/dashboard/widgets/perimeter_tab_widget.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/plantation_header.dart';
import '../../../data/models/device_model.dart';
import 'perimeter_radar_widget.dart';

class PerimeterTabWidget extends StatelessWidget {
  final List<DeviceModel> devices;

  const PerimeterTabWidget({super.key, required this.devices});

  @override
  Widget build(BuildContext context) {
    final intruded = devices.where((d) => d.isIntrusi).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _header(intruded),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          child: Column(
            children: [
              PerimeterRadarWidget(
                devices: devices,
                onNodeSelected: (d) => _showDetail(context, d),
              ),
              const SizedBox(height: 18),
              for (var i = 0; i < devices.length; i += 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _card(context, devices[i])),
                        const SizedBox(width: 12),
                        Expanded(
                          child: i + 1 < devices.length
                              ? _card(context, devices[i + 1])
                              : const SizedBox(),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(List<DeviceModel> intruded) {
    final alert = intruded.isNotEmpty;
    final online = devices.where((d) => d.isOnline).length;
    final allOnline = online > 0 && online == devices.length;
    final accent = alert
        ? const Color(0xFFFFB4A9)
        : allOnline
        ? AppColors.safe
        : AppColors.warning;
    final calmTitle = online == 0
        ? 'Sensor Tidak\nTerhubung'
        : allOnline
        ? 'Seluruh Area\nTerlindungi'
        : 'Pemantauan\nTidak Lengkap';
    final battery = devices.isEmpty
        ? 0
        : devices.fold<int>(0, (sum, d) => sum + d.baterai) ~/ devices.length;

    return PlantationHeader(
      alert: alert,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset('assets/images/logo.png', width: 36, height: 36),
              const SizedBox(width: 10),
              const Text(
                'SawitGuard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Container(width: 24, height: 2, color: accent),
              const SizedBox(width: 8),
              Text(
                'STATUS PERIMETER',
                style: TextStyle(
                  color: accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            !alert
                ? calmTitle
                : intruded.length == 1
                ? 'Intrusi di\nBlok ${intruded.first.directionName}'
                : 'Intrusi di\n${intruded.length} Blok',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 31,
              height: 1.15,
              letterSpacing: -0.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.38),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                _stat('$online/${devices.length}', 'Sensor online'),
                _separator(),
                _stat('$battery%', 'Rata-rata baterai'),
                _separator(),
                _stat('${intruded.length}', 'Intrusi aktif'),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _separator() => Container(width: 1, height: 28, color: Colors.white24);

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, DeviceModel d) {
    final alert = d.isIntrusi;
    final offline = !alert && !d.isOnline;
    final color = alert
        ? AppColors.danger
        : offline
        ? AppColors.warning
        : AppColors.safe;
    final soft = alert ? Colors.white70 : AppColors.textMuted;

    return Material(
      color: alert ? const Color(0xFF8E2B23) : AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => _showDetail(context, d),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    alert
                        ? Icons.warning_rounded
                        : offline
                        ? Icons.sensors_off
                        : Icons.verified_user,
                    color: alert ? Colors.white : color,
                    size: 20,
                  ),
                  const Spacer(),
                  Text(
                    alert
                        ? 'Intrusi'
                        : offline
                        ? 'Offline'
                        : 'Aman',
                    style: TextStyle(
                      color: alert ? Colors.white : color,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Blok ${d.directionName}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                d.namaLokasi.split(' - ').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: soft, fontSize: 12),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: (d.baterai / 100).clamp(0.0, 1.0),
                  minHeight: 5,
                  backgroundColor: Colors.black26,
                  color: alert ? Colors.white : AppColors.gold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Baterai ${d.baterai}%',
                style: TextStyle(color: soft, fontSize: 11),
              ),
              Text(
                DateFormatter.toRelative(d.lastUpdated),
                style: TextStyle(color: soft, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context, DeviceModel d) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                d.namaLokasi,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _detail(
                'Status',
                d.isIntrusi
                    ? 'Intrusi'
                    : d.isOnline
                    ? 'Aman'
                    : 'Tidak diketahui (offline)',
              ),
              _detail('PIR HC-SR501', d.pirLabel),
              _detail('Radar LD2410', d.radarLabel),
              _detail('Baterai', '${d.baterai}%'),
              _detail(
                'Sinyal LoRa',
                d.sinyalRssi == null
                    ? '-'
                    : '${d.sinyalRssi} dBm (${d.signalQuality})',
              ),
              _detail('Data terakhir', DateFormatter.toReadable(d.lastUpdated)),
              _detail('ID perangkat', d.id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
