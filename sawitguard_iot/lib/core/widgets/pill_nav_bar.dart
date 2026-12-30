import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PillNavItem {
  final IconData icon;
  final String label;
  final int badge;

  const PillNavItem(this.icon, this.label, {this.badge = 0});
}

/// Navigasi bawah dengan pil yang meluncur (dan sedikit memanjang) ke tab
/// yang diketuk.
class PillNavBar extends StatefulWidget {
  final List<PillNavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  const PillNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  @override
  State<PillNavBar> createState() => _PillNavBarState();
}

class _PillNavBarState extends State<PillNavBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: 1,
  );

  // Posisi tepi kiri & kanan pil, dalam satuan slot
  late double _fromLeft = widget.index.toDouble();
  late double _fromRight = widget.index + 1.0;

  double _edge(double from, double to, Curve curve) =>
      lerpDouble(from, to, curve.transform(_controller.value))!;

  // Tepi yang searah gerak bergerak lebih dulu, tepi belakang menyusul
  (double, double) _edges(int target) {
    final movingRight = target >= _fromLeft;
    const lead = Curves.easeOutCubic;
    const trail = Curves.easeInOutCubic;
    return (
      _edge(_fromLeft, target.toDouble(), movingRight ? trail : lead),
      _edge(_fromRight, target + 1.0, movingRight ? lead : trail),
    );
  }

  @override
  void didUpdateWidget(PillNavBar old) {
    super.didUpdateWidget(old);
    if (old.index == widget.index) return;
    final (left, right) = _edges(old.index);
    _fromLeft = left;
    _fromRight = right;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            height: 54,
            child: LayoutBuilder(
              builder: (context, box) {
                final slot = box.maxWidth / widget.items.length;
                return Stack(
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        final (left, right) = _edges(widget.index);
                        return Positioned(
                          left: left * slot + 4,
                          width: (right - left) * slot - 8,
                          top: 0,
                          bottom: 0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.safe.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(27),
                            ),
                          ),
                        );
                      },
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < widget.items.length; i++)
                          Expanded(child: _buildItem(i)),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int i) {
    final item = widget.items[i];
    final selected = i == widget.index;
    final color = selected ? AppColors.safe : AppColors.textMuted;

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: () => widget.onTap(i),
        borderRadius: BorderRadius.circular(27),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: item.badge > 0,
              backgroundColor: AppColors.danger,
              label: Text('${item.badge}'),
              child: Icon(item.icon, size: 21, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
