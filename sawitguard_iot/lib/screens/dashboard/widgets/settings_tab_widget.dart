// lib/screens/dashboard/widgets/settings_tab_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../providers/device_provider.dart';
import '../../../providers/auth_provider.dart';

class SettingsTabWidget extends StatelessWidget {
  const SettingsTabWidget({super.key});

  Widget _section(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color ?? AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final devices = context.watch<DeviceProvider>().devices;
    final user = auth.currentUser;
    final userModel = auth.userModel;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section('Akun', [
              _row(
                'Nama',
                [userModel?.nama, user?.displayName].firstWhere(
                  (n) => n != null && n.trim().isNotEmpty,
                  orElse: () => 'Pengelola Kebun',
                )!,
              ),
              _row('Email', user?.email ?? '-'),
              if (userModel?.noHp.isNotEmpty == true)
                _row('No. HP', userModel!.noHp),
            ]),
            _section('Status Perangkat', [
              if (devices.isEmpty) _row('Belum ada perangkat', '-'),
              for (final d in devices)
                _row(
                  d.namaLokasi,
                  '${d.status} · Baterai ${d.baterai}%\n'
                  '${DateFormatter.toRelative(d.lastUpdated)}',
                  color: d.isIntrusi ? AppColors.danger : null,
                ),
            ]),
            _section('Tentang Sistem', [
              _row('Sensor', 'PIR dan radar microwave'),
              _row('Komunikasi', 'LoRa ke gateway ESP32'),
              _row('Database', 'Firebase Realtime Database'),
              _row('Versi aplikasi', AppConstants.appVersion),
            ]),

            // Emergency Hotlines Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.contact_phone_rounded,
                        color: AppColors.accentBlue,
                        size: 22,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Kontak Darurat',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildContactTile(
                    title: 'Pos Keamanan Satpam Kebun',
                    subtitle: 'Regu Jaga Malam Blok A-D',
                    phone: '0812-7890-4321',
                    icon: Icons.shield_rounded,
                    color: AppColors.safe,
                  ),
                  const Divider(color: AppColors.borderSubtle, height: 20),
                  _buildContactTile(
                    title: 'Bhabinkamtibmas / Polsek',
                    subtitle: 'Sentra Pelayanan Kepolisian (SPKT)',
                    phone: '110 / 0811-2233-4455',
                    icon: Icons.local_police_rounded,
                    color: AppColors.accentBlue,
                  ),
                  const Divider(color: AppColors.borderSubtle, height: 20),
                  _buildContactTile(
                    title: 'Regu Pemadam Kebakaran & BPBD',
                    subtitle: 'Siaga Karhutla & Evakuasi Darurat',
                    phone: '113 / 112',
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.danger,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Sign Out Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () async {
                  final nav = Navigator.of(context);
                  await auth.signOut();
                  nav.pushNamedAndRemoveUntil('/login', (route) => false);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Keluar dari Aplikasi',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile({
    required String title,
    required String subtitle,
    required String phone,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withAlpha(60)),
          ),
          child: Text(
            phone,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }
}
