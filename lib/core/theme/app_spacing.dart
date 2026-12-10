import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;

  static const double cardRadius = 20;
  static const double buttonRadius = 16;
  static const double inputRadius = 16;
  static const double chipRadius = 99;
  static const double largeRadius = 28;
  static const double navigationRadius = 26;
  static const double tightRadius = 6;
  static const double smallRadius = 8;
  static const double avatarRadius = 16;
  static const double profileAvatarRadius = 36;
  static const double compactWidthBreakpoint = 380;
  static const double wideWidthBreakpoint = 900;
  static const double maxContentWidth = 1100;
  static const double heroOverlap = 24;
  static const double navBarHeight = 76;
  static const double floatingNavBottomPadding = 112;
  static const double borderWidth = 1;
  static const double focusBorderWidth = 1.5;

  static const cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
  );
  static const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(buttonRadius)),
  );
  static const cardShadow = [
    BoxShadow(color: Color(0x1FC45100), blurRadius: 28, offset: Offset(0, 8)),
  ];
}
