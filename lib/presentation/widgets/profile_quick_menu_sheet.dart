import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../../logic/theme/theme_cubit.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/my_uploads_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/upload_note_screen.dart';
import 'common/app_snackbar.dart';
import 'common/user_avatar.dart';

/// Half-screen banking-style profile quick-menu bottom sheet triggered by
/// tapping the profile avatar in the hero / app bar.
class ProfileQuickMenuSheet extends StatelessWidget {
  const ProfileQuickMenuSheet({super.key, this.onOpenSavedTab});

  final VoidCallback? onOpenSavedTab;

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onOpenSavedTab,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSpacing.largeRadius),
      ),
    ),
    builder: (_) => ProfileQuickMenuSheet(onOpenSavedTab: onOpenSavedTab),
  );

  void _openFullProfile(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(onOpenSavedTab: onOpenSavedTab),
      ),
    );
  }

  void _openAppearanceSelector(BuildContext context) {
    Navigator.of(context).pop();
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (_) => const _CompactAppearanceSheet(),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign in again with your NUML account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogCtx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthCubit>().logout();
    if (!context.mounted) return;
    AppSnackBar.info(
      context,
      'You have been logged out',
      aboveBottomNav: false,
    );
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final authState = context.watch<AuthCubit>().state;
    final user = authState is Authenticated ? authState.user : null;
    final unreadCount = context.watch<NotificationsCubit>().state.unreadCount;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.62;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                UserAvatar(
                  user: user,
                  radius: 26,
                  onTap: () => _openFullProfile(context),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Guest Student',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        user?.email ?? 'Sign in with @numl.edu.pk',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (user != null)
                        Text(
                          '${user.department} · Semester ${user.semester}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Open full profile',
                  onPressed: () => _openFullProfile(context),
                  icon: Icon(Icons.edit_outlined, color: colors.primary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.05,
              children: [
                _QuickTile(
                  icon: Icons.person_outline_rounded,
                  label: 'My Profile',
                  onTap: () => _openFullProfile(context),
                ),
                _QuickTile(
                  icon: Icons.cloud_upload_outlined,
                  label: 'My Uploads',
                  onTap: () {
                    Navigator.of(context).pop();
                    if (user == null) {
                      UploadNoteScreen.open(context);
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MyUploadsScreen(),
                        ),
                      );
                    }
                  },
                ),
                _QuickTile(
                  icon: Icons.bookmark_border_rounded,
                  label: 'Saved Notes',
                  onTap: () {
                    Navigator.of(context).pop();
                    onOpenSavedTab?.call();
                  },
                ),
                _QuickTile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  badgeCount: unreadCount,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            NotificationsScreen(onOpenSavedTab: onOpenSavedTab),
                      ),
                    );
                  },
                ),
                _QuickTile(
                  icon: Icons.palette_outlined,
                  label: 'Appearance',
                  onTap: () => _openAppearanceSelector(context),
                ),
                _QuickTile(
                  icon: Icons.help_outline_rounded,
                  label: 'Help & Support',
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const HelpSupportScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            if (user != null)
              SizedBox(
                width: double.infinity,
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.buttonRadius,
                    ),
                  ),
                  leading: Icon(Icons.logout_rounded, color: colors.error),
                  title: Text(
                    'Log out',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => _confirmLogout(context),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LoginScreen(allowBack: true),
                          ),
                        );
                      },
                      child: const Text('Sign in'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const RegisterScreen(allowBack: true),
                          ),
                        );
                      },
                      child: const Text('Create account'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Badge(
                backgroundColor: AppColors.primaryAccent,
                isLabelVisible: badgeCount > 0,
                label: Text(badgeCount > 9 ? '9+' : '$badgeCount'),
                child: Icon(icon, color: colors.primary, size: 24),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactAppearanceSheet extends StatelessWidget {
  const _CompactAppearanceSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = context.watch<ThemeCubit>().state;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.outlineVariant,
                borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Appearance', style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Choose how NoteNest looks across all screens.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.settings_suggest_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {current},
              onSelectionChanged: (selection) {
                final next = selection.single;
                context.read<ThemeCubit>().setThemeMode(next);
                final label = switch (next) {
                  ThemeMode.system => 'System',
                  ThemeMode.light => 'Light',
                  ThemeMode.dark => 'Dark',
                };
                AppSnackBar.info(context, 'Appearance set to $label');
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    );
  }
}
