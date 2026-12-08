import 'package:flutter/animation.dart';

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 300);
  static const slow = Duration(milliseconds: 600);
  static const hero = Duration(milliseconds: 900);
  static const splash = Duration(milliseconds: 2800);
  static const kenBurns = Duration(seconds: 12);
  static const reviewAutoplay = Duration(seconds: 5);
  static const staggerStep = Duration(milliseconds: 60);

  static const easeOutCubic = Curves.easeOutCubic;
  static const emphasized = Curves.easeInOutCubicEmphasized;
  static const pop = Curves.easeOutBack;
}
