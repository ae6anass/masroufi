import 'package:flutter/material.dart';
import '../theme/masroufi_theme.dart';

/// Peint le motif géométrique Zellige marocain subtil et les halos radiaux
/// de la carte héroïque du tableau de bord.
class ZelligeHeroBackground extends StatelessWidget {
  final bool isAlert;
  final Widget child;

  const ZelligeHeroBackground({
    super.key,
    required this.isAlert,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isAlert
            ? MasroufiColors.terracottaAlert
            : MasroufiColors.emeraldMa,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: (isAlert
                    ? MasroufiColors.terracotta
                    : MasroufiColors.emeraldMa)
                .withValues(alpha: 0.36),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: CustomPaint(
          painter: _ZelligePainter(),
          child: child,
        ),
      ),
    );
  }
}

class _ZelligePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Halo radial en haut à droite
    final topRightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.75),
        radius: 0.9,
        colors: [
          Colors.white.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, topRightPaint);

    // Halo ambre chaud en bas à gauche
    final bottomLeftPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.8, 0.85),
        radius: 0.85,
        colors: [
          MasroufiColors.amberMa.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bottomLeftPaint);

    // Motif géométrique Zellige répétitif (44x44)
    final strokePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    const tile = 44.0;
    for (double y = 0; y < size.height + tile; y += tile) {
      for (double x = 0; x < size.width + tile; x += tile) {
        final path = Path()
          ..moveTo(x + 22, y + 2)
          ..lineTo(x + 27.5, y + 16.5)
          ..lineTo(x + 42, y + 22)
          ..lineTo(x + 27.5, y + 27.5)
          ..lineTo(x + 22, y + 42)
          ..lineTo(x + 16.5, y + 27.5)
          ..lineTo(x + 2, y + 22)
          ..lineTo(x + 16.5, y + 16.5)
          ..close();
        canvas.drawPath(path, strokePaint);
        canvas.drawCircle(Offset(x + 22, y + 22), 4, strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
