import 'package:flutter/material.dart';
import '../theme/yawmy_theme.dart';

/// Lightweight, resolution-independent brand illustration.
class OrganicArtwork extends StatelessWidget {
  const OrganicArtwork({required this.icon, required this.variant, super.key});

  final IconData icon;
  final int variant;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 208,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(64),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF24594B), YawmyTheme.forest],
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: OrganicCurvesPainter(variant: variant),
                  ),
                ),
              ),
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: YawmyTheme.lime,
                  borderRadius: BorderRadius.circular(36),
                ),
                child: Icon(icon, size: 54, color: YawmyTheme.forest),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrganicCurvesPainter extends CustomPainter {
  const OrganicCurvesPainter({required this.variant});

  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final fill = Paint()..color = YawmyTheme.lime.withValues(alpha: 0.08);
    final path =
        Path()
          ..moveTo(0, h * 0.72)
          ..cubicTo(w * 0.3, h * 0.35, w * 0.57, h * 0.98, w, h * 0.45)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
    canvas.drawPath(path, fill);
    final stroke =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = YawmyTheme.lime.withValues(alpha: 0.20);
    for (var i = 0; i < 3; i++) {
      final radius = w * (0.32 + i * 0.12);
      canvas.drawCircle(
        Offset(w * (0.70 - variant * 0.08), h * 0.25),
        radius,
        stroke,
      );
    }
    canvas.drawCircle(
      Offset(w * 0.18, h * 0.25),
      w * 0.035,
      Paint()..color = YawmyTheme.lime.withValues(alpha: 0.65),
    );
  }

  @override
  bool shouldRepaint(covariant OrganicCurvesPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
