import 'package:flutter/material.dart';

/// Header berfoto kebun sawit. Foto diberi lapisan merah saat ada intrusi.
class PlantationHeader extends StatelessWidget {
  final Widget child;
  final bool alert;

  const PlantationHeader({super.key, required this.child, this.alert = false});

  @override
  Widget build(BuildContext context) {
    // Lapisan gelap agar teks putih tetap terbaca di atas foto
    final shade = alert ? const Color(0xFF5A0F0B) : const Color(0xFF06170F);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/kebun_sawit.png'),
            fit: BoxFit.cover,
            // Condong ke kanan agar tandan buah tetap terlihat
            alignment: Alignment(0.35, -0.4),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                shade.withValues(alpha: 0.88),
                shade.withValues(alpha: alert ? 0.55 : 0.3),
              ],
            ),
          ),
          child: CustomPaint(
            painter: _WavePainter(alert),
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 44),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Judul halaman di atas [PlantationHeader].
class PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? action;

  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return PlantationHeader(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

/// Dua lapis bukit gelap yang bergelombang di bagian bawah foto.
class _WavePainter extends CustomPainter {
  final bool alert;

  _WavePainter(this.alert);

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final far = alert ? const Color(0xFF6E201B) : const Color(0xFF15503A);
    final near = alert ? const Color(0xFF35100E) : const Color(0xFF0B2A1E);
    _wave(canvas, size, h - 46, far.withValues(alpha: 0.85));
    _wave(canvas, size, h - 22, near);
  }

  void _wave(Canvas canvas, Size size, double top, Color color) {
    final w = size.width;
    final path = Path()
      ..moveTo(0, top + 10)
      ..quadraticBezierTo(w * 0.3, top - 14, w * 0.6, top + 6)
      ..quadraticBezierTo(w * 0.82, top + 18, w, top - 4)
      ..lineTo(w, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.alert != alert;
}
