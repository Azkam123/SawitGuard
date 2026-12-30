import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Gambar yang pecah menjadi ribuan partikel lalu menyatu kembali tepat di
/// tempatnya. Pada [progress] 0 dan 1 partikel berada di posisi gambar asli.
/// Ukurannya mengikuti ruang yang diberikan induk.
class ParticlePortrait extends StatefulWidget {
  final String asset;
  final Animation<double> progress;

  const ParticlePortrait({
    super.key,
    required this.asset,
    required this.progress,
  });

  @override
  State<ParticlePortrait> createState() => _ParticlePortraitState();
}

class _Particle {
  final Offset home; // relatif 0..1
  final Offset scatter; // simpangan terjauh
  final int color;
  final double delay;

  const _Particle(this.home, this.scatter, this.color, this.delay);
}

class _ParticlePortraitState extends State<ParticlePortrait> {
  static const int _grid = 96;

  List<_Particle> _particles = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await rootBundle.load(widget.asset);
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: _grid,
      targetHeight: _grid,
    );
    final image = (await codec.getNextFrame()).image;
    final pixels = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    image.dispose();
    codec.dispose();
    if (pixels == null || !mounted) return;

    final random = math.Random(7);
    final particles = <_Particle>[];
    for (var y = 0; y < _grid; y++) {
      for (var x = 0; x < _grid; x++) {
        final i = (y * _grid + x) * 4;
        final r = pixels.getUint8(i);
        final g = pixels.getUint8(i + 1);
        final b = pixels.getUint8(i + 2);
        final a = pixels.getUint8(i + 3);
        if (a < 128) continue; // latar transparan

        final angle = random.nextDouble() * math.pi * 2;
        final radius = 0.12 + random.nextDouble() * 0.45;
        particles.add(
          _Particle(
            Offset((x + 0.5) / _grid, (y + 0.5) / _grid),
            Offset(math.cos(angle) * radius, math.sin(angle) * radius),
            0xFF000000 | (r << 16) | (g << 8) | b,
            random.nextDouble() * 0.25,
          ),
        );
      }
    }

    setState(() => _particles = particles);
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _ParticlePainter(_particles, widget.progress, _grid),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final Animation<double> progress;
  final int grid;

  _ParticlePainter(this.particles, this.progress, this.grid)
    : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty) return;
    // Semua partikel digambar dalam satu panggilan (2 segitiga per titik)
    final positions = Float32List(particles.length * 12);
    final colors = Int32List(particles.length * 6);
    final dot = size.width / grid * 1.1;

    for (var n = 0; n < particles.length; n++) {
      final p = particles[n];
      final local = ((progress.value - p.delay) / (1 - 0.25)).clamp(0.0, 1.0);
      // 0 -> 1 -> 0: menyebar lalu kembali
      final spread = math.sin(Curves.easeInOut.transform(local) * math.pi);
      final x = (p.home.dx + p.scatter.dx * spread) * size.width - dot / 2;
      final y = (p.home.dy + p.scatter.dy * spread) * size.height - dot / 2;

      positions.setAll(n * 12, [
        x, y, x + dot, y, x, y + dot, //
        x + dot, y, x + dot, y + dot, x, y + dot,
      ]);
      colors.fillRange(n * 6, n * 6 + 6, p.color);
    }

    canvas.drawVertices(
      ui.Vertices.raw(ui.VertexMode.triangles, positions, colors: colors),
      BlendMode.dst,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.particles != particles;
}
