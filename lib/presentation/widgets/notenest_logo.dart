import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class NoteNestLogo extends StatelessWidget {
  const NoteNestLogo({
    super.key,
    this.size = 88,
    this.showMark = true,
    this.showWordmark = true,
    this.showTagline = false,
    this.markAnimation,
    this.wordmarkColor,
    this.taglineColor,
  });

  final double size;
  final bool showMark;
  final bool showWordmark;
  final bool showTagline;
  final Animation<double>? markAnimation;
  final Color? wordmarkColor;
  final Color? taglineColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        wordmarkColor ?? (isDark ? AppColors.white : AppColors.textPrimary);
    final subColor =
        taglineColor ??
        (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showMark)
          AnimatedBuilder(
            animation: markAnimation ?? kAlwaysCompleteAnimation,
            builder: (context, _) => CustomPaint(
              size: Size.square(size),
              painter: _NoteNestMarkPainter(
                progress: markAnimation?.value ?? 1,
              ),
            ),
          ),
        if (showWordmark) ...[
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: AppTextStyles.textTheme(Theme.of(context).brightness)
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
              children: [
                TextSpan(
                  text: 'Note',
                  style: TextStyle(color: baseColor),
                ),
                const TextSpan(
                  text: 'Nest',
                  style: TextStyle(color: AppColors.accent),
                ),
              ],
            ),
          ),
        ],
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            AppConstants.appTagline,
            textAlign: TextAlign.center,
            style: AppTextStyles.textTheme(Theme.of(context).brightness)
                .bodySmall
                ?.copyWith(color: subColor),
          ),
        ],
      ],
    );
  }
}

class _NoteNestMarkPainter extends CustomPainter {
  const _NoteNestMarkPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.width * 0.24;
    final tile = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(tile, Paint()..color = AppColors.surfaceElevated);
    canvas.drawRRect(
      tile,
      Paint()
        ..color = AppColors.primaryAccent.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale);
    final strokePaint = Paint()
      ..color = AppColors.secondaryAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final book = Path()
      ..moveTo(50, 37)
      ..cubicTo(40, 30, 29, 30, 20, 34)
      ..lineTo(20, 60)
      ..cubicTo(31, 56, 41, 58, 50, 66)
      ..moveTo(50, 37)
      ..cubicTo(60, 30, 71, 30, 80, 34)
      ..lineTo(80, 60)
      ..cubicTo(68, 56, 59, 58, 50, 66)
      ..moveTo(50, 37)
      ..lineTo(50, 66);
    for (final metric in book.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.clamp(0, 1)),
        strokePaint,
      );
    }

    final nest = Path()
      ..moveTo(20, 67)
      ..quadraticBezierTo(50, 88, 80, 67)
      ..moveTo(27, 73)
      ..quadraticBezierTo(50, 91, 73, 73);
    for (final metric in nest.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.clamp(0, 1)),
        strokePaint..strokeWidth = 3.2,
      );
    }

    final sparkPaint = Paint()..color = AppColors.logoSpark;
    final spark = Path()
      ..moveTo(73, 17)
      ..lineTo(76, 25)
      ..lineTo(84, 28)
      ..lineTo(76, 31)
      ..lineTo(73, 39)
      ..lineTo(70, 31)
      ..lineTo(62, 28)
      ..lineTo(70, 25)
      ..close();
    if (progress >= 0.7) canvas.drawPath(spark, sparkPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _NoteNestMarkPainter oldDelegate) =>
      progress != oldDelegate.progress;
}
