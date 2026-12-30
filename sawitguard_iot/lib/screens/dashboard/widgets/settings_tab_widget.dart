// lib/screens/dashboard/widgets/settings_tab_widget.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/auth_provider.dart';
import 'profile_header.dart';

class SettingsTabWidget extends StatelessWidget {
  const SettingsTabWidget({super.key});

  Widget _section(String title, List<(String, String)> rows) {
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
          Text(
            title,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 13)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;
    final profile = auth.userModel;
    final name = [profile?.nama, user?.displayName].firstWhere(
      (n) => n != null && n.trim().isNotEmpty && n != 'Pengguna',
      orElse: () => 'Isi nama pemilik',
    )!;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ProfileHeader(
          key: ValueKey(user?.uid),
          uid: user?.uid ?? '',
          name: name,
          contact: [
            user?.email ?? '-',
            if (profile?.noHp.isNotEmpty == true) profile!.noHp,
          ].join('  ·  '),
          onRename: auth.updateName,
        ),
        const SizedBox(height: 16),
        _section('Kontak darurat', const [
          ('Pos keamanan kebun', '0812-7890-4321'),
          ('Polisi', '110 / 0811-2233-4455'),
          ('Pemadam & BPBD', '113 / 112'),
        ]),
        _section('Tentang sistem', const [
          ('Sensor PIR', 'HC-SR501'),
          ('Sensor radar', 'Radar LD2410, FMCW 24 GHz'),
          ('Komunikasi', 'LoRa 433 MHz ke gateway ESP32'),
          ('Database', 'Firebase Realtime Database'),
          ('Versi', AppConstants.appVersion),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: OutlinedButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              await auth.signOut();
              nav.pushNamedAndRemoveUntil('/login', (route) => false);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.borderSubtle),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Keluar'),
          ),
        ),
      ],
    );
  }
}
