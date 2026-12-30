// lib/screens/dashboard/widgets/perimeter_radar_widget.dart
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/device_model.dart';

/// Denah kebun: barisan pohon sawit dengan sensor di tiap sisi.
class PerimeterRadarWidget extends StatelessWidget {
  final List<DeviceModel> devices;
  final ValueChanged<DeviceModel> onNodeSelected;

  const PerimeterRadarWidget({
    super.key,
    required this.devices,
    required this.onNodeSelected,
  });

  static const _sides = {
    'Utara': Alignment.topCenter,
    'Selatan': Alignment.bottomCenter,
    'Barat': Alignment.centerLeft,
    'Timur': Alignment.centerRight,
  };

  @override
  Widget build(BuildContext context) {
    final alerts = {
      for (final d in devices)
        if (d.isIntrusi) d.directionName,
    };

    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 17),
              child: CustomPaint(painter: _GrovePainter(alerts)),
            ),
          ),
          for (final d in devices)
            if (_sides[d.directionName] != null)
              Align(alignment: _sides[d.directionName]!, child: _marker(d)),
        ],
      ),
    );
  }

  Widget _marker(DeviceModel d) {
    final offline = !d.isIntrusi && !d.isOnline;
    final color = d.isIntrusi
        ? AppColors.danger
        : offline
        ? AppColors.warning
        : AppColors.safe;
    return Material(
      color: color,
      elevation: 3,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: () => onNodeSelected(d),
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                d.isIntrusi
                    ? Icons.warning_rounded
                    : offline
                    ? Icons.sensors_off
                    : Icons.sensors,
                size: 14,
                color: d.isIntrusi ? Colors.white : AppColors.background,
              ),
              const SizedBox(width: 5),
              Text(
                d.directionName,
                style: TextStyle(
                  color: d.isIntrusi ? Colors.white : AppColors.background,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrovePainter extends CustomPainter {
  final Set<String> alerts;

  _GrovePainter(this.alerts);

  @override
  void paint(Canvas canvas, Size size) {
    final area = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(22),
    );
    canvas.drawRRect(area, Paint()..color = AppColors.surface);

    // Pohon sawit dilihat dari atas, ditanam selang-seling
    final frond = Paint()
      ..color = AppColors.safe.withValues(alpha: 0.28)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final fruit = Paint()..color = AppColors.gold.withValues(alpha: 0.7);
    const rows = 4;
    const columns = 8;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < columns - (r.isOdd ? 1 : 0); c++) {
        final center = Offset(
          size.width * (c + 0.5 + (r.isOdd ? 0.5 : 0)) / columns,
          size.height * (r + 0.5) / rows,
        );
        for (var k = 0; k < 6; k++) {
          canvas.drawLine(
            center,
            center + Offset.fromDirection(k * 1.047, 9),
            frond,
          );
        }
        canvas.drawCircle(center, 2.2, fruit);
      }
    }

    // Sisi yang diterobos menyala merah
    final edge = Paint()
      ..color = AppColors.danger
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    final lines = {
      'Utara': (Offset(24, 0), Offset(w - 24, 0)),
      'Selatan': (Offset(24, h), Offset(w - 24, h)),
      'Barat': (Offset(0, 24), Offset(0, h - 24)),
      'Timur': (Offset(w, 24), Offset(w, h - 24)),
    };
    canvas.drawRRect(
      area,
      Paint()
        ..color = AppColors.borderSubtle
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (final side in alerts) {
      final line = lines[side];
      if (line != null) canvas.drawLine(line.$1, line.$2, edge);
    }
  }

  @override
  bool shouldRepaint(_GrovePainter old) =>
      old.alerts.length != alerts.length || !old.alerts.containsAll(alerts);
}
