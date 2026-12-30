import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'particle_portrait.dart';

/// Logo pembuka: perisai muncul memantul lalu mengapung dengan gelombang
/// sinyal di atasnya. Saat [burst] berjalan, perisai pecah jadi partikel dan
/// menyatu lagi di tempat yang sama.
class AnimatedLogo extends StatefulWidget {
  final double size;
  final Animation<double> burst;

  const AnimatedLogo({super.key, required this.burst, this.size = 260});

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo>
    with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..forward();
  late final AnimationController _loop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _enter.dispose();
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return SizedBox.square(
      dimension: size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_enter, _loop]),
        builder: (context, shield) {
          final grow = Curves.easeOutBack.transform(_enter.value);
          final wave = _loop.value * math.pi * 2;
          return Transform.translate(
            offset: Offset(0, math.sin(wave) * size * 0.02),
            child: Transform.scale(
              scale: 0.4 + 0.6 * grow,
              child: Opacity(
                opacity: math.min(1, _enter.value * 2),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _SignalPainter(_loop.value)),
                    ),
                    // Rasio kotak = rasio logo_shield.png (310 x 323)
                    Positioned(
                      left: size * 0.14,
                      width: size * 0.72,
                      top: size * 0.245,
                      height: size * 0.75,
                      child: shield!,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Gambar tajam memudar selagi partikel menggantikannya
            AnimatedBuilder(
              animation: widget.burst,
              builder: (context, image) {
                final t = widget.burst.value;
                final out = 1 - t / 0.08;
                final back = (t - 0.85) / 0.15;
                return Opacity(
                  opacity: math.max(out, back).clamp(0.0, 1.0),
                  child: image,
                );
              },
              child: Image.asset(
                'assets/images/logo_shield.png',
                fit: BoxFit.fill,
              ),
            ),
            AnimatedBuilder(
              animation: widget.burst,
              builder: (context, particles) => Visibility(
                visible: widget.burst.value > 0 && widget.burst.value < 1,
                maintainState: true,
                child: particles!,
              ),
              child: ParticlePortrait(
                asset: 'assets/images/logo_shield.png',
                progress: widget.burst,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignalPainter extends CustomPainter {
  final double progress;

  _SignalPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.265);
    for (var i = 0; i < 3; i++) {
      // Busur menyala berurutan dari yang terdalam ke terluar
      final phase = (progress - i * 0.18) % 1.0;
      final glow = math.max(0.0, 1 - phase * 2);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: size.width * (0.09 + i * 0.07)),
        -math.pi * 0.76,
        math.pi * 0.52,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = size.width * 0.028
          ..color = const Color(
            0xFF9CFF7A,
          ).withValues(alpha: 0.25 + glow * 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(_SignalPainter old) => old.progress != progress;
}
