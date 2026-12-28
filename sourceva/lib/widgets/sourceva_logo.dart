import 'package:material_ui/material_ui.dart';

import '../utils/app_colors.dart';

/// Vector Sourceva logo combining a search lens ("Find"), a check mark
/// ("Verify"), and balanced organic framing ("Understand").
class SourcevaLogo extends StatelessWidget {
  const SourcevaLogo({
    super.key,
    this.size = 104,
    this.showSurface = true,
  });

  final double size;
  final bool showSurface;

  @override
  Widget build(BuildContext context) {
    final Widget mark = CustomPaint(
      size: Size.square(size * 0.62),
      painter: const _SourcevaMarkPainter(),
    );

    if (!showSurface) {
      return SizedBox.square(dimension: size, child: Center(child: mark));
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepGreen.withValues(alpha: 0.32),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Center(child: mark),
    );
  }
}

class _SourcevaMarkPainter extends CustomPainter {
  const _SourcevaMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    // Soft light-green leaf shield backdrop
    final Path shieldPath = Path()
      ..moveTo(w * 0.46, h * 0.04)
      ..cubicTo(w * 0.72, h * 0.04, w * 0.9, h * 0.2, w * 0.88, h * 0.44)
      ..cubicTo(w * 0.86, h * 0.68, w * 0.66, h * 0.86, w * 0.42, h * 0.86)
      ..cubicTo(w * 0.18, h * 0.86, w * 0.04, h * 0.68, w * 0.04, h * 0.44)
      ..cubicTo(w * 0.04, h * 0.22, w * 0.22, h * 0.04, w * 0.46, h * 0.04)
      ..close();

    final Paint backdropPaint = Paint()
      ..color = AppColors.lightGreen
      ..style = PaintingStyle.fill;
    canvas.drawPath(shieldPath, backdropPaint);

    // Search ring ("Find")
    final Offset lensCenter = Offset(w * 0.43, h * 0.43);
    final double lensRadius = w * 0.26;
    final Paint ringPaint = Paint()
      ..color = AppColors.darkGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.1
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(lensCenter, lensRadius, ringPaint);

    // Magnifier handle
    final Paint handlePaint = Paint()
      ..color = AppColors.primaryGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.11
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.63, h * 0.63),
      Offset(w * 0.87, h * 0.87),
      handlePaint,
    );

    // Crisp check mark inside lens ("Verify")
    final Path checkPath = Path()
      ..moveTo(w * 0.31, h * 0.43)
      ..lineTo(w * 0.4, h * 0.52)
      ..lineTo(w * 0.55, h * 0.35);
    final Paint checkPaint = Paint()
      ..color = AppColors.emeraldAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(checkPath, checkPaint);

    // Subtle spark dot ("Understand")
    final Paint dotPaint = Paint()
      ..color = AppColors.darkGreen
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.78, h * 0.18), w * 0.055, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SourcevaMarkPainter oldDelegate) => false;
}
