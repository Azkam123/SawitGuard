// lib/core/widgets/agro_motion_background.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AgroMotionVariant { login, dashboard, minimal }

/// Latar polos. Versi animasi dihapus agar tampilan lebih bersih dan
/// aplikasi tidak menggambar ulang terus-menerus saat diam.
class AgroMotionBackground extends StatelessWidget {
  final Widget child;
  final AgroMotionVariant variant;
  final bool isIntrusionAlert;

  const AgroMotionBackground({
    super.key,
    required this.child,
    this.variant = AgroMotionVariant.dashboard,
    this.isIntrusionAlert = false,
  });

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: AppColors.background, child: child);
}
