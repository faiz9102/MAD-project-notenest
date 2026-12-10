import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';

class BackdropImage extends StatefulWidget {
  const BackdropImage({
    super.key,
    required this.assetPath,
    this.child,
    this.kenBurns = false,
    this.overlay = AppColors.heroOverlay,
    this.scrimOpacity = 0.58,
    this.imageAlignment = Alignment.center,
  });

  final String assetPath;
  final Widget? child;
  final bool kenBurns;
  final Gradient overlay;
  final double scrimOpacity;
  final Alignment imageAlignment;

  @override
  State<BackdropImage> createState() => _BackdropImageState();
}

class _BackdropImageState extends State<BackdropImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.kenBurns,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.kenBurns || MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _fallback() => CustomPaint(
    painter: _CinematicPatternPainter(
      showAcademicScene:
          widget.assetPath.contains('hero_bg') ||
          widget.assetPath.contains('auth_bg'),
    ),
    child: const SizedBox.expand(),
  );

  @override
  Widget build(BuildContext context) {
    final background = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => Transform.scale(
        scale: 1 + (_controller.value * 0.08),
        child: Image.asset(
          widget.assetPath,
          fit: BoxFit.cover,
          alignment: widget.imageAlignment,
          errorBuilder: (context, error, stackTrace) => _fallback(),
        ),
      ),
    );

    return RepaintBoundary(
      child: ClipRect(
        child: Stack(
          fit: widget.child == null ? StackFit.expand : StackFit.passthrough,
          children: [
            Positioned.fill(child: background),
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.black.withValues(alpha: widget.scrimOpacity),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: widget.overlay),
              ),
            ),
            ?widget.child,
          ],
        ),
      ),
    );
  }
}

class _CinematicPatternPainter extends CustomPainter {
  const _CinematicPatternPainter({this.showAcademicScene = false});

  final bool showAcademicScene;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF17222C),
            AppColors.backgroundAlt,
            AppColors.background,
          ],
        ).createShader(rect),
    );
    final line = Paint()
      ..color = AppColors.heroGrid
      ..strokeWidth = 0.7;
    for (double x = 0; x < size.width; x += 38) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = 0; y < size.height; y += 38) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.primaryAccent.withValues(alpha: 0.22),
              AppColors.primaryAccent.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(size.width * 0.76, size.height * 0.43),
              radius: size.width * 0.6,
            ),
          );
    canvas.drawRect(rect, glow);
    final arcPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.48),
      size.width * 0.36,
      arcPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.48),
      size.width * 0.43,
      arcPaint,
    );
    if (showAcademicScene) _drawAcademicScene(canvas, size);
  }

  void _drawAcademicScene(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final glow = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.secondaryAccent.withValues(alpha: 0.17),
              AppColors.secondaryAccent.withValues(alpha: 0),
            ],
          ).createShader(
            Rect.fromCircle(
              center: Offset(width * 0.72, height * 0.46),
              radius: width * 0.42,
            ),
          );
    canvas.drawRect(Offset.zero & size, glow);

    final building = Path()
      ..moveTo(width * 0.36, height * 0.35)
      ..lineTo(width * 0.65, height * 0.19)
      ..lineTo(width * 0.98, height * 0.35)
      ..lineTo(width * 0.95, height * 0.39)
      ..lineTo(width * 0.39, height * 0.39)
      ..close();
    canvas.drawPath(
      building,
      Paint()..color = const Color(0xFF27343B).withValues(alpha: 0.88),
    );
    canvas.drawRect(
      Rect.fromLTRB(width * 0.41, height * 0.38, width * 0.95, height * 0.68),
      Paint()..color = const Color(0xFF1A252D).withValues(alpha: 0.94),
    );

    final trim = Paint()
      ..color = AppColors.secondaryAccent.withValues(alpha: 0.32)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(width * 0.39, height * 0.39),
      Offset(width * 0.96, height * 0.39),
      trim,
    );
    for (var column = 0; column < 6; column++) {
      final x = width * (0.44 + column * 0.093);
      canvas.drawRect(
        Rect.fromLTRB(x, height * 0.41, x + width * 0.012, height * 0.68),
        Paint()..color = const Color(0xFF53616A).withValues(alpha: 0.38),
      );
      if (column != 2 && column != 3) {
        _drawWindow(
          canvas,
          Rect.fromLTWH(
            x + width * 0.02,
            height * 0.47,
            width * 0.045,
            height * 0.1,
          ),
        );
      }
    }

    final entrance = Rect.fromLTRB(
      width * 0.65,
      height * 0.49,
      width * 0.72,
      height * 0.68,
    );
    canvas.drawRect(
      entrance,
      Paint()..color = const Color(0xFF0C1218).withValues(alpha: 0.9),
    );
    canvas.drawLine(
      entrance.topLeft,
      entrance.topRight,
      Paint()
        ..color = AppColors.secondaryAccent.withValues(alpha: 0.4)
        ..strokeWidth = 1.5,
    );
    canvas.drawRect(
      Rect.fromLTRB(width * 0.37, height * 0.68, width, height * 0.71),
      Paint()..color = const Color(0xFF101820).withValues(alpha: 0.95),
    );

    _drawBook(
      canvas,
      Rect.fromLTWH(width * 0.73, height * 0.79, width * 0.24, height * 0.055),
      const Color(0xFF76513A),
    );
    _drawBook(
      canvas,
      Rect.fromLTWH(width * 0.77, height * 0.735, width * 0.19, height * 0.055),
      const Color(0xFF3F5B59),
    );
    _drawBook(
      canvas,
      Rect.fromLTWH(width * 0.81, height * 0.68, width * 0.15, height * 0.055),
      const Color(0xFF8A6737),
    );
    canvas.drawLine(
      Offset(width * 0.5, height * 0.85),
      Offset(width, height * 0.85),
      Paint()
        ..color = AppColors.secondaryAccent.withValues(alpha: 0.18)
        ..strokeWidth = 1,
    );
  }

  void _drawWindow(Canvas canvas, Rect rect) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2)),
      Paint()..color = AppColors.secondaryAccent.withValues(alpha: 0.44),
    );
    canvas.drawLine(
      Offset(rect.center.dx, rect.top),
      Offset(rect.center.dx, rect.bottom),
      Paint()..color = const Color(0xFF202A30).withValues(alpha: 0.9),
    );
  }

  void _drawBook(Canvas canvas, Rect rect, Color cover) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()..color = cover.withValues(alpha: 0.82),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(3), const Radius.circular(2)),
      Paint()..color = const Color(0xFFD8CBB2).withValues(alpha: 0.54),
    );
    canvas.drawLine(
      Offset(rect.left + 7, rect.top + 2),
      Offset(rect.left + 7, rect.bottom - 2),
      Paint()
        ..color = cover.withValues(alpha: 0.9)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _CinematicPatternPainter oldDelegate) =>
      showAcademicScene != oldDelegate.showAcademicScene;
}
