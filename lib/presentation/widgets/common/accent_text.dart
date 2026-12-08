import 'package:flutter/material.dart';

class AccentText extends StatelessWidget {
  const AccentText({
    super.key,
    required this.before,
    required this.accent,
    this.after = '',
    this.style,
    this.textAlign,
    this.accentColor,
  });

  final String before;
  final String accent;
  final String after;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: style ?? Theme.of(context).textTheme.displaySmall,
      children: [
        TextSpan(text: before),
        TextSpan(
          text: accent,
          style: TextStyle(
            color: accentColor ?? Theme.of(context).colorScheme.secondary,
          ),
        ),
        TextSpan(text: after),
      ],
    ),
    textAlign: textAlign,
  );
}
