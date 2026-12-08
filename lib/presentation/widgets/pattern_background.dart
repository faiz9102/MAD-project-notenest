import 'package:flutter/material.dart';

class PatternBackground extends StatelessWidget {
  const PatternBackground({
    super.key,
    this.child,
    this.opacity = 0.045,
    this.academicDoodles = true,
  });

  final Widget? child;
  final double opacity;
  final bool academicDoodles;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary
        .withValues(alpha: opacity);
    return CustomPaint(
      painter: _PatternPainter(color: color, academicDoodles: academicDoodles),
      child: child,
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter({required this.color, required this.academicDoodles});

  final Color color;
  final bool academicDoodles;

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()..color = color;
    for (double y = 16; y < size.height; y += 24) {
      for (double x = 16; x < size.width; x += 24) {
        canvas.drawCircle(Offset(x, y), 1.1, dotPaint);
      }
    }
    if (!academicDoodles) return;

    final linePaint = Paint()
      ..color = color.withValues(alpha: color.a * 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawBook(canvas, Offset(size.width * 0.12, size.height * 0.25), linePaint);
    _drawPencil(
      canvas,
      Offset(size.width * 0.84, size.height * 0.2),
      linePaint,
    );
    _drawCap(canvas, Offset(size.width * 0.8, size.height * 0.66), linePaint);
    _drawBulb(canvas, Offset(size.width * 0.16, size.height * 0.78), linePaint);
    _drawBookmark(
      canvas,
      Offset(size.width * 0.56, size.height * 0.48),
      linePaint,
    );
  }

  void _drawBook(Canvas canvas, Offset origin, Paint paint) {
    final path = Path()
      ..moveTo(origin.dx, origin.dy)
      ..quadraticBezierTo(
        origin.dx + 12,
        origin.dy - 5,
        origin.dx + 22,
        origin.dy + 2,
      )
      ..lineTo(origin.dx + 22, origin.dy + 21)
      ..quadraticBezierTo(
        origin.dx + 11,
        origin.dy + 13,
        origin.dx,
        origin.dy + 18,
      )
      ..close()
      ..moveTo(origin.dx + 22, origin.dy + 2)
      ..quadraticBezierTo(
        origin.dx + 33,
        origin.dy - 5,
        origin.dx + 44,
        origin.dy,
      )
      ..lineTo(origin.dx + 44, origin.dy + 18)
      ..quadraticBezierTo(
        origin.dx + 33,
        origin.dy + 13,
        origin.dx + 22,
        origin.dy + 21,
      );
    canvas.drawPath(path, paint);
  }

  void _drawPencil(Canvas canvas, Offset origin, Paint paint) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(-0.65);
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(28, 0)
      ..lineTo(28, 7)
      ..lineTo(0, 7)
      ..close()
      ..moveTo(28, 0)
      ..lineTo(34, 3.5)
      ..lineTo(28, 7);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawCap(Canvas canvas, Offset origin, Paint paint) {
    final path = Path()
      ..moveTo(origin.dx, origin.dy + 8)
      ..lineTo(origin.dx + 18, origin.dy)
      ..lineTo(origin.dx + 36, origin.dy + 8)
      ..lineTo(origin.dx + 18, origin.dy + 16)
      ..close()
      ..moveTo(origin.dx + 8, origin.dy + 12)
      ..lineTo(origin.dx + 8, origin.dy + 23)
      ..quadraticBezierTo(
        origin.dx + 18,
        origin.dy + 30,
        origin.dx + 28,
        origin.dy + 23,
      )
      ..lineTo(origin.dx + 28, origin.dy + 12);
    canvas.drawPath(path, paint);
  }

  void _drawBulb(Canvas canvas, Offset origin, Paint paint) {
    final bulb = Path()
      ..moveTo(origin.dx + 8, origin.dy + 17)
      ..cubicTo(
        origin.dx - 3,
        origin.dy + 2,
        origin.dx + 25,
        origin.dy - 3,
        origin.dx + 22,
        origin.dy + 14,
      )
      ..quadraticBezierTo(
        origin.dx + 21,
        origin.dy + 20,
        origin.dx + 17,
        origin.dy + 23,
      )
      ..lineTo(origin.dx + 10, origin.dy + 23)
      ..close()
      ..moveTo(origin.dx + 11, origin.dy + 27)
      ..lineTo(origin.dx + 17, origin.dy + 27)
      ..moveTo(origin.dx + 12, origin.dy + 31)
      ..lineTo(origin.dx + 16, origin.dy + 31);
    canvas.drawPath(bulb, paint);
  }

  void _drawBookmark(Canvas canvas, Offset origin, Paint paint) {
    final path = Path()
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(origin.dx + 14, origin.dy)
      ..lineTo(origin.dx + 14, origin.dy + 23)
      ..lineTo(origin.dx + 7, origin.dy + 18)
      ..lineTo(origin.dx, origin.dy + 23)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PatternPainter oldDelegate) =>
      color != oldDelegate.color ||
      academicDoodles != oldDelegate.academicDoodles;
}
