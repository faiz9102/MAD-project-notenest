import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

enum CardGraphicType { notes, saved, pastPapers, lectureSlides }

/// Subtle themed vector backdrop graphic rendered behind card content
/// (stats tiles and offer cards) so cards feel rich and tactile in both
/// Light and Dark themes.
class CardBackdropGraphic extends StatelessWidget {
  const CardBackdropGraphic({
    super.key,
    required this.type,
    required this.accentColor,
    this.compact = false,
  });

  final CardGraphicType type;
  final Color accentColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accentColor.withValues(alpha: isDark ? 0.06 : 0.05),
              accentColor.withValues(alpha: isDark ? 0.16 : 0.13),
            ],
          ),
        ),
        child: CustomPaint(
          painter: _CardGraphicPainter(
            type: type,
            accent: accentColor,
            isDark: isDark,
            compact: compact,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _CardGraphicPainter extends CustomPainter {
  const _CardGraphicPainter({
    required this.type,
    required this.accent,
    required this.isDark,
    required this.compact,
  });

  final CardGraphicType type;
  final Color accent;
  final bool isDark;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final glowCenter = Offset(size.width * 0.88, size.height * 0.82);
    final glowRadius = math.max(size.width, size.height) * 0.72;
    canvas.drawCircle(
      glowCenter,
      glowRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: isDark ? 0.22 : 0.18),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );

    final stroke = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.34 : 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.4 : 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillSoft = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.14 : 0.11)
      ..style = PaintingStyle.fill;

    final fillHighlight = Paint()
      ..color = (isDark ? AppColors.white : accent).withValues(
        alpha: isDark ? 0.08 : 0.07,
      )
      ..style = PaintingStyle.fill;

    switch (type) {
      case CardGraphicType.notes:
        _drawNotesGraphic(canvas, size, stroke, fillSoft, fillHighlight);
      case CardGraphicType.saved:
        _drawSavedGraphic(canvas, size, stroke, fillSoft, fillHighlight);
      case CardGraphicType.pastPapers:
        _drawPastPapersGraphic(canvas, size, stroke, fillSoft, fillHighlight);
      case CardGraphicType.lectureSlides:
        _drawSlidesGraphic(canvas, size, stroke, fillSoft, fillHighlight);
    }
  }

  void _drawNotesGraphic(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint fillSoft,
    Paint fillHighlight,
  ) {
    final scale = compact ? 0.62 : 1.0;
    canvas.save();
    canvas.translate(
      size.width - (compact ? 42 : 92),
      size.height - (compact ? 46 : 94),
    );
    canvas.scale(scale);

    // Back tilted page
    canvas.save();
    canvas.rotate(-0.14);
    final backPage = RRect.fromRectAndRadius(
      const Rect.fromLTWH(4, 10, 56, 70),
      const Radius.circular(8),
    );
    canvas.drawRRect(backPage, fillHighlight);
    canvas.drawRRect(backPage, stroke);
    canvas.restore();

    // Front notebook sheet
    canvas.save();
    canvas.rotate(0.08);
    final frontPage = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 6, 58, 72),
      const Radius.circular(8),
    );
    canvas.drawRRect(frontPage, fillSoft);
    canvas.drawRRect(frontPage, stroke);

    // Ruled lines on notebook
    for (var i = 0; i < 4; i++) {
      final y = 24.0 + i * 11.0;
      final lineWidth = i == 3 ? 24.0 : 36.0;
      canvas.drawLine(Offset(31, y), Offset(31 + lineWidth, y), stroke);
    }
    canvas.restore();

    // Small flying open book above
    if (!compact) {
      final bookPath = Path()
        ..moveTo(-18, 22)
        ..quadraticBezierTo(-6, 14, 4, 24)
        ..quadraticBezierTo(14, 14, 26, 22);
      canvas.drawPath(bookPath, stroke);
    }
    canvas.restore();
  }

  void _drawSavedGraphic(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint fillSoft,
    Paint fillHighlight,
  ) {
    final scale = compact ? 0.62 : 1.0;
    canvas.save();
    canvas.translate(
      size.width - (compact ? 38 : 82),
      size.height - (compact ? 44 : 88),
    );
    canvas.scale(scale);

    // Back bookmark ribbon
    canvas.save();
    canvas.rotate(-0.12);
    final backRibbon = Path()
      ..moveTo(6, 12)
      ..lineTo(44, 12)
      ..lineTo(44, 72)
      ..lineTo(25, 58)
      ..lineTo(6, 72)
      ..close();
    canvas.drawPath(backRibbon, fillHighlight);
    canvas.drawPath(backRibbon, stroke);
    canvas.restore();

    // Front bookmark ribbon
    canvas.save();
    canvas.rotate(0.09);
    final frontRibbon = Path()
      ..moveTo(26, 6)
      ..lineTo(64, 6)
      ..lineTo(64, 68)
      ..lineTo(45, 54)
      ..lineTo(26, 68)
      ..close();
    canvas.drawPath(frontRibbon, fillSoft);
    canvas.drawPath(frontRibbon, stroke);
    canvas.restore();

    // Sparkle dot
    canvas.drawCircle(const Offset(12, 6), 3.5, fillSoft);
    canvas.drawCircle(const Offset(12, 6), 3.5, stroke);
    canvas.restore();
  }

  void _drawPastPapersGraphic(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint fillSoft,
    Paint fillHighlight,
  ) {
    final scale = compact ? 0.62 : 1.0;
    canvas.save();
    canvas.translate(
      size.width - (compact ? 42 : 90),
      size.height - (compact ? 46 : 92),
    );
    canvas.scale(scale);

    // Exam sheet
    canvas.save();
    canvas.rotate(0.07);
    final sheet = RRect.fromRectAndRadius(
      const Rect.fromLTWH(16, 8, 60, 72),
      const Radius.circular(8),
    );
    canvas.drawRRect(sheet, fillSoft);
    canvas.drawRRect(sheet, stroke);

    // Exam lines
    for (var i = 0; i < 3; i++) {
      final y = 26.0 + i * 11.0;
      canvas.drawLine(Offset(28, y), Offset(62, y), stroke);
    }

    // Verified / grade seal circle
    canvas.drawCircle(const Offset(56, 60), 11, fillHighlight);
    canvas.drawCircle(const Offset(56, 60), 11, stroke);
    final check = Path()
      ..moveTo(51, 60)
      ..lineTo(54.5, 63.5)
      ..lineTo(61.5, 56.5);
    canvas.drawPath(check, stroke);
    canvas.restore();
    canvas.restore();
  }

  void _drawSlidesGraphic(
    Canvas canvas,
    Size size,
    Paint stroke,
    Paint fillSoft,
    Paint fillHighlight,
  ) {
    final scale = compact ? 0.62 : 1.0;
    canvas.save();
    canvas.translate(
      size.width - (compact ? 46 : 98),
      size.height - (compact ? 42 : 84),
    );
    canvas.scale(scale);

    // Back slide frame
    final backSlide = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 6, 74, 52),
      const Radius.circular(8),
    );
    canvas.drawRRect(backSlide, fillHighlight);
    canvas.drawRRect(backSlide, stroke);

    // Front slide frame
    final frontSlide = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 16, 74, 52),
      const Radius.circular(8),
    );
    canvas.drawRRect(frontSlide, fillSoft);
    canvas.drawRRect(frontSlide, stroke);

    // Mini chart bars on slide
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(30, 44, 8, 14),
        const Radius.circular(2),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(42, 36, 8, 22),
        const Radius.circular(2),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(54, 28, 8, 30),
        const Radius.circular(2),
      ),
      stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CardGraphicPainter oldDelegate) =>
      type != oldDelegate.type ||
      accent != oldDelegate.accent ||
      isDark != oldDelegate.isDark ||
      compact != oldDelegate.compact;
}
