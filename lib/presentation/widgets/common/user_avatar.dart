import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/user_model.dart';

/// Single reusable user avatar widget displayed across Hero, Quick Menu,
/// Profile screen, and Notifications. Shows the user's uploaded photo when
/// present, falling back to an accent gradient circle with initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.radius = AppSpacing.avatarRadius,
    this.showCameraBadge = false,
    this.isLoading = false,
    this.onTap,
  });

  final UserModel? user;
  final double radius;
  final bool showCameraBadge;
  final bool isLoading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatarBytes = user?.avatarBytes;
    final hasPhoto = avatarBytes != null && avatarBytes.isNotEmpty;
    final diameter = radius * 2;

    Widget avatar = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: hasPhoto
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.accentGradient,
              ),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.28),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasPhoto
          ? Image.memory(
              avatarBytes,
              fit: BoxFit.cover,
              width: diameter,
              height: diameter,
              errorBuilder: (_, _, _) => _initialsFallback(context),
            )
          : _initialsFallback(context),
    );

    if (isLoading) {
      avatar = Stack(
        alignment: Alignment.center,
        children: [
          avatar,
          Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.black.withValues(alpha: 0.45),
            ),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      );
    }

    if (showCameraBadge) {
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primaryAccent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.surface,
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 14,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      );
    }

    if (onTap == null) return avatar;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: avatar,
    );
  }

  Widget _initialsFallback(BuildContext context) {
    final text = user != null ? user!.initials : 'G';
    final fontSize = (radius * 0.72).clamp(11.0, 26.0);
    return Center(
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
          fontSize: fontSize,
        ),
      ),
    );
  }
}
