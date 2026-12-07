import 'package:flutter/material.dart';

enum GeoShape { circle, square, diamond, triangle }

const List<Color> kPalette = [
  Color(0xFFF87171), // أحمر
  Color(0xFFFBBF24), // أصفر
  Color(0xFF34D399), // أخضر
  Color(0xFF2FB6FF), // أزرق
  Color(0xFFA78BFA), // بنفسجي
  Color(0xFFFB7185), // وردي
];

/// صندوق شكل هندسي (دائرة، مربع، معيّن، مثلث) مع تلوين حسب الحالة.
class GeoTile extends StatelessWidget {
  const GeoTile({
    super.key,
    required this.shape,
    required this.color,
    this.size = 64,
    this.selected = false,
    this.correct = false,
    this.wrong = false,
  });

  final GeoShape shape;
  final Color color;
  final double size;
  final bool selected;
  final bool correct;
  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final effective = correct
        ? const Color(0xFF34D399)
        : (wrong ? const Color(0xFFF87171) : color);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: const Size(double.infinity, double.infinity),
        painter: _ShapePainter(
          shape: shape,
          color: effective,
          borderColor: selected
              ? effective.withValues(alpha: 0.5)
              : effective.withValues(alpha: 0.25),
          borderWidth: selected ? 3 : 0,
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter({
    required this.shape,
    required this.color,
    required this.borderColor,
    required this.borderWidth,
  });

  final GeoShape shape;
  final Color color;
  final Color borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - borderWidth / 2;
    final paint = Paint()..color = color;
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    switch (shape) {
      case GeoShape.circle:
        final r = radius * 0.82;
        canvas.drawCircle(center, r, paint);
        if (borderWidth > 0) canvas.drawCircle(center, r, borderPaint);
      case GeoShape.square:
        final r = radius * 0.72;
        final rect = Rect.fromCenter(center: center, width: r * 2, height: r * 2);
        canvas.drawRect(rect, paint);
        if (borderWidth > 0) canvas.drawRect(rect, borderPaint);
      case GeoShape.diamond:
        final r = radius * 0.85;
        final path = Path()
          ..moveTo(center.dx, center.dy - r)
          ..lineTo(center.dx + r, center.dy)
          ..lineTo(center.dx, center.dy + r)
          ..lineTo(center.dx - r, center.dy)
          ..close();
        canvas.drawPath(path, paint);
        if (borderWidth > 0) canvas.drawPath(path, borderPaint);
      case GeoShape.triangle:
        final r = radius * 0.9;
        final path = Path()
          ..moveTo(center.dx, center.dy - r)
          ..lineTo(center.dx + r, center.dy + r * 0.8)
          ..lineTo(center.dx - r, center.dy + r * 0.8)
          ..close();
        canvas.drawPath(path, paint);
        if (borderWidth > 0) canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShapePainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.color != color ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth;
}
