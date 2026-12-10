import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

enum AppSnackBarType { success, error, info, warning }

abstract final class AppSnackBar {
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void show(
    BuildContext context,
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
    String? actionLabel,
    VoidCallback? onAction,
    bool aboveBottomNav = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messenger =
        messengerKey.currentState ?? ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final (icon, accentColor) = switch (type) {
      AppSnackBarType.success => (
        Icons.check_circle_rounded,
        AppColors.snackbarSuccess,
      ),
      AppSnackBarType.error => (Icons.error_rounded, AppColors.snackbarError),
      AppSnackBarType.warning => (
        Icons.warning_amber_rounded,
        AppColors.snackbarWarning,
      ),
      AppSnackBarType.info => (Icons.info_rounded, AppColors.snackbarInfo),
    };

    final bgColor = isDark
        ? AppColors.snackbarDarkBg
        : AppColors.snackbarLightBg;
    final fgColor = isDark ? AppColors.white : AppColors.lightTextPrimary;

    final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      dismissDirection: DismissDirection.horizontal,
      duration: const Duration(seconds: 3),
      elevation: 6,
      backgroundColor: bgColor,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        aboveBottomNav
            ? AppSpacing.navBarHeight + AppSpacing.md
            : AppSpacing.md,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        side: BorderSide.none,
      ),
      content: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: accentColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, color: accentColor, size: 22),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          message,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: fgColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      if (actionLabel != null && onAction != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        TextButton(
                          onPressed: () {
                            messenger.hideCurrentSnackBar();
                            onAction();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: accentColor,
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                          ),
                          child: Text(
                            actionLabel,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: accentColor,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  static void success(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    bool aboveBottomNav = true,
  }) => show(
    context,
    message,
    type: AppSnackBarType.success,
    actionLabel: actionLabel,
    onAction: onAction,
    aboveBottomNav: aboveBottomNav,
  );

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    bool aboveBottomNav = true,
  }) => show(
    context,
    message,
    type: AppSnackBarType.error,
    actionLabel: actionLabel,
    onAction: onAction,
    aboveBottomNav: aboveBottomNav,
  );

  static void info(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    bool aboveBottomNav = true,
  }) => show(
    context,
    message,
    type: AppSnackBarType.info,
    actionLabel: actionLabel,
    onAction: onAction,
    aboveBottomNav: aboveBottomNav,
  );

  static void warning(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
    bool aboveBottomNav = true,
  }) => show(
    context,
    message,
    type: AppSnackBarType.warning,
    actionLabel: actionLabel,
    onAction: onAction,
    aboveBottomNav: aboveBottomNav,
  );
}
