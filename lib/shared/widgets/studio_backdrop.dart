import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Fast 60fps architectural dot-grid + subtle radial aurora glow backdrop.
class StudioBackdrop extends StatelessWidget {
  final Widget child;

  const StudioBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Stack(
      children: [
        Positioned.fill(
          child: ColoredBox(color: p.canvas),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _StudioGridPainter(
                dotColor: p.hairline.withValues(alpha: p.id.isDark ? 0.55 : 0.7),
                glowPrimary: p.primary.withValues(alpha: p.id.isDark ? 0.14 : 0.07),
                glowSecondary:
                    p.secondary.withValues(alpha: p.id.isDark ? 0.09 : 0.04),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _StudioGridPainter extends CustomPainter {
  final Color dotColor;
  final Color glowPrimary;
  final Color glowSecondary;

  const _StudioGridPainter({
    required this.dotColor,
    required this.glowPrimary,
    required this.glowSecondary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle radial ambient glow at top
    final rect = Offset.zero & size;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -0.85),
        radius: 1.05,
        colors: [glowPrimary, glowSecondary, Colors.transparent],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, glowPaint);

    // 2. Crisp architectural dot matrix (28px spacing)
    final dotPaint = Paint()
      ..color = dotColor
      ..strokeCap = StrokeCap.round;

    const step = 28.0;
    for (double x = 14; x < size.width; x += step) {
      for (double y = 14; y < size.height * 0.65; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StudioGridPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor ||
      oldDelegate.glowPrimary != glowPrimary ||
      oldDelegate.glowSecondary != glowSecondary;
}

