import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/note_repository.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../widgets/common/app_back_button.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/content_sheet.dart';
import '../widgets/common/fade_slide_in.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/empty_state_widget.dart';
import 'note_detail_screen.dart';
import 'profile_screen.dart';
import 'upload_note_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.onOpenSavedTab});

  final VoidCallback? onOpenSavedTab;

  bool _isToday(DateTime dt) {
    final now = DateTime.now();
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }

  Future<void> _handleTap(BuildContext context, NotificationModel item) async {
    await context.read<NotificationsCubit>().markAsRead(item.id);
    if (!context.mounted) return;

    if (item.noteId != null) {
      final note = await context.read<NoteRepository>().getNoteById(
        item.noteId!,
      );
      if (!context.mounted) return;
      if (note != null) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => NoteDetailScreen(note: note)),
        );
        return;
      }
    }

    if (item.type == AppNotificationType.tip) {
      if (item.title.toLowerCase().contains('upload')) {
        await UploadNoteScreen.open(context);
      } else if (item.title.toLowerCase().contains('profile')) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProfileScreen(onOpenSavedTab: onOpenSavedTab),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final userId = authState is Authenticated ? authState.user.id : null;

    return Scaffold(
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          final items = state.notifications;
          final todayItems = items.where((n) => _isToday(n.createdAt)).toList();
          final earlierItems = items
              .where((n) => !_isToday(n.createdAt))
              .toList();

          return RefreshIndicator(
            onRefresh: () =>
                context.read<NotificationsCubit>().loadForUser(userId),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: HeroSection(
                    assetPath: 'assets/images/section_bg_2.jpg',
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xs,
                      AppSpacing.lg,
                      AppSpacing.xxl + AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const AppBackButton(onDarkHero: true),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                'Notifications',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (state.unreadCount > 0)
                              TextButton(
                                onPressed: () {
                                  context
                                      .read<NotificationsCubit>()
                                      .markAllAsRead();
                                  AppSnackBar.info(
                                    context,
                                    'All notifications marked as read',
                                    aboveBottomNav: false,
                                  );
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.secondaryAccent,
                                ),
                                child: const Text('Mark all as read'),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          state.unreadCount > 0
                              ? '${state.unreadCount} unread updates'
                              : 'Stay updated on your NUML activity',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ContentSheet(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xxl,
                    ),
                    child: state.isLoading
                        ? const Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.xxl,
                            ),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : items.isEmpty
                        ? const EmptyStateWidget(
                            icon: Icons.notifications_none_rounded,
                            title: "You're all caught up",
                            subtitle: 'Notifications about your account, uploads, and NUML study tips will appear here.',
                          )
                        : Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: AppSpacing.maxContentWidth,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (todayItems.isNotEmpty) ...[
                                    Text(
                                      'Today',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    for (
                                      var i = 0;
                                      i < todayItems.length;
                                      i++
                                    ) ...[
                                      FadeSlideIn(
                                        index: i,
                                        child: _NotificationTile(
                                          item: todayItems[i],
                                          onTap: () => _handleTap(
                                            context,
                                            todayItems[i],
                                          ),
                                          onDismissed: () {
                                            context
                                                .read<NotificationsCubit>()
                                                .deleteNotification(
                                                  todayItems[i].id,
                                                );
                                            AppSnackBar.info(
                                              context,
                                              'Notification removed',
                                              aboveBottomNav: false,
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                    ],
                                  ],
                                  if (earlierItems.isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      'Earlier',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    for (
                                      var i = 0;
                                      i < earlierItems.length;
                                      i++
                                    ) ...[
                                      FadeSlideIn(
                                        index: i,
                                        child: _NotificationTile(
                                          item: earlierItems[i],
                                          onTap: () => _handleTap(
                                            context,
                                            earlierItems[i],
                                          ),
                                          onDismissed: () {
                                            context
                                                .read<NotificationsCubit>()
                                                .deleteNotification(
                                                  earlierItems[i].id,
                                                );
                                            AppSnackBar.info(
                                              context,
                                              'Notification removed',
                                              aboveBottomNav: false,
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                    ],
                                  ],
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.item,
    required this.onTap,
    required this.onDismissed,
  });

  final NotificationModel item;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, accentColor) = switch (item.type) {
      AppNotificationType.welcome => (
        Icons.waving_hand_rounded,
        AppColors.primaryAccent,
      ),
      AppNotificationType.upload => (
        Icons.cloud_done_rounded,
        AppColors.snackbarSuccess,
      ),
      AppNotificationType.profile => (
        Icons.person_outline_rounded,
        AppColors.docx,
      ),
      AppNotificationType.password => (
        Icons.lock_outline_rounded,
        AppColors.snackbarWarning,
      ),
      AppNotificationType.tip => (
        Icons.lightbulb_outline_rounded,
        AppColors.secondaryAccent,
      ),
      AppNotificationType.info => (
        Icons.notifications_outlined,
        colors.primary,
      ),
    };

    return Dismissible(
      key: ValueKey('notif_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.white),
      ),
      child: Card(
        color: item.isRead
            ? colors.surface
            : colors.primaryContainer.withValues(alpha: 0.25),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(
                      AppSpacing.buttonRadius,
                    ),
                  ),
                  child: Icon(icon, color: accentColor, size: 22),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: item.isRead
                                    ? FontWeight.w600
                                    : FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!item.isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        item.body,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        DateFormat.jm().add_yMMMd().format(item.createdAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
