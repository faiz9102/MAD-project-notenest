import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/note_model.dart';
import '../../data/models/semester_model.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/directory/directory_state.dart';
import '../../logic/notifications/notifications_cubit.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/common/accent_text.dart';
import '../widgets/common/animated_pressable.dart';
import '../widgets/common/app_snackbar.dart';
import '../widgets/common/card_backdrop_graphic.dart';
import '../widgets/common/department_filter_dropdown.dart';
import '../widgets/common/fade_slide_in.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/hero_section.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/shimmer_box.dart';
import '../widgets/common/stat_tile.dart';
import '../widgets/common/user_avatar.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import '../widgets/notenest_logo.dart';
import '../widgets/profile_quick_menu_sheet.dart';
import '../widgets/semester_card.dart';
import 'note_detail_screen.dart';
import 'notifications_screen.dart';
import 'upload_note_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.onOpenDirectoryTab,
    this.onOpenSavedTab,
  });

  final VoidCallback onOpenDirectoryTab;
  final VoidCallback? onOpenSavedTab;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openNoteDetail(NoteModel note) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => NoteDetailScreen(note: note)),
    );
  }

  void _toggleBookmark(NoteModel note, bool wasSaved) {
    context.read<SavedBloc>().add(ToggleSaveNote(note));
    if (wasSaved) {
      AppSnackBar.info(context, 'Removed "${note.title}" from Saved');
    } else {
      AppSnackBar.success(context, 'Saved "${note.title}" for quick access');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocBuilder<DirectoryBloc, DirectoryState>(
      builder: (context, directoryState) => BlocBuilder<SavedBloc, SavedState>(
        builder: (context, savedState) =>
            _buildDashboard(context, directoryState, savedState),
      ),
    ),
  );

  Widget _buildDashboard(
    BuildContext context,
    DirectoryState directoryState,
    SavedState savedState,
  ) {
    final isSearching = directoryState.searchQuery.isNotEmpty;
    final notes = isSearching
        ? directoryState.filteredSearchResults
        : directoryState.filteredRecentNotes;
    final savedIds = savedState is SavedLoaded
        ? savedState.savedIds
        : const <String>{};
    final authState = context.watch<AuthCubit>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bandAlt = isDark
        ? AppColors.backgroundAlt
        : AppColors.lightBackgroundAlt;

    return RefreshIndicator(
      onRefresh: () async =>
          context.read<DirectoryBloc>().add(const LoadDirectoryHome()),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: _DashboardHero(
              onStartLearning: widget.onOpenDirectoryTab,
              onUploadNotes: () => UploadNoteScreen.open(context),
              onNotifications: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => NotificationsScreen(
                    onOpenSavedTab: widget.onOpenSavedTab,
                  ),
                ),
              ),
              onProfile: () => ProfileQuickMenuSheet.show(
                context,
                onOpenSavedTab: widget.onOpenSavedTab,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: _FeatureMarquee()),
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickySearchBarDelegate(
              topPadding: MediaQuery.paddingOf(context).top,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              borderColor: Theme.of(context).colorScheme.outlineVariant,
              child: _centeredContent(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: _HeroSearch(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {});
                          context.read<DirectoryBloc>().add(SearchNotes(value));
                        },
                        onClear: () {
                          _searchController.clear();
                          setState(() {});
                          context.read<DirectoryBloc>().add(
                            const SearchNotes(''),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      flex: 4,
                      child: DepartmentFilterDropdown(
                        selectedDepartment:
                            directoryState.activeDepartmentFilter,
                        onChanged: (dept) => context.read<DirectoryBloc>().add(
                          FilterByDepartment(dept),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ColoredBox(
              color: bandAlt,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: _centeredContent(child: _offers(context)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _centeredContent(
              child: _semesterSection(context, directoryState),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: _centeredContent(
                child: _categoryFilter(context, directoryState),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _centeredContent(
              child: _stats(context, directoryState, savedState),
            ),
          ),
          ..._recentUploadsSlivers(
            context,
            directoryState,
            notes,
            savedIds,
            currentUserId,
            isSearching,
          ),
          SliverToBoxAdapter(
            child: ColoredBox(
              color: bandAlt,
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                child: _centeredContent(child: const _CommunitySection()),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _centeredContent(child: const _DashboardFooter()),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.floatingNavBottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _centeredContent({
    required Widget child,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
      child: Padding(padding: padding, child: child),
    ),
  );

  Widget _stats(
    BuildContext context,
    DirectoryState directoryState,
    SavedState savedState,
  ) {
    final savedCount = savedState is SavedLoaded ? savedState.notes.length : 0;
    final papers = directoryState.recentNotes
        .where((note) => note.category == NoteCategory.pastPaper)
        .length;

    return FadeSlideIn(
      index: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: StatTile(
                value: directoryState.recentNotes.length,
                label: 'Notes',
                icon: Icons.menu_book_outlined,
                compact: true,
                graphic: CardGraphicType.notes,
                accentColor: AppColors.secondaryAccent,
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: StatTile(
                value: savedCount,
                label: 'Saved',
                icon: Icons.bookmark_border_rounded,
                compact: true,
                graphic: CardGraphicType.saved,
                accentColor: AppColors.markdown,
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: StatTile(
                value: papers,
                label: 'Past Papers',
                icon: Icons.history_edu_outlined,
                compact: true,
                graphic: CardGraphicType.pastPapers,
                accentColor: AppColors.pdf,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryFilter(BuildContext context, DirectoryState state) =>
      FadeSlideIn(
        index: 2,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: CategoryFilterBar(
            selectedCategory: state.activeCategoryFilter,
            onSelected: (category) =>
                context.read<DirectoryBloc>().add(FilterByCategory(category)),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xxs,
            ),
          ),
        ),
      );

  Widget _offers(BuildContext context) =>
      FadeSlideIn(index: 3, child: _OffersSection(onSelected: _openOffer));

  void _openOffer(int index) {
    final bloc = context.read<DirectoryBloc>();
    switch (index) {
      case 0:
        bloc.add(const ResetDirectoryToRoot());
        widget.onOpenDirectoryTab();
      case 1:
        bloc.add(const FilterByCategory(NoteCategory.pastPaper));
        widget.onOpenDirectoryTab();
      case 2:
        bloc.add(const ResetDirectoryToRoot());
        widget.onOpenDirectoryTab();
      case 3:
        widget.onOpenSavedTab?.call();
    }
  }

  Widget _semesterSection(BuildContext context, DirectoryState state) =>
      FadeSlideIn(
        index: 4,
        child: _SemesterSection(
          semesters: state.semesters,
          onViewAll: widget.onOpenDirectoryTab,
          onSelect: (semester) {
            context.read<DirectoryBloc>().add(SelectSemester(semester));
            widget.onOpenDirectoryTab();
          },
        ),
      );

  List<Widget> _recentUploadsSlivers(
    BuildContext context,
    DirectoryState state,
    List<NoteModel> notes,
    Set<String> savedIds,
    String? currentUserId,
    bool isSearching,
  ) => [
    SliverToBoxAdapter(
      child: _centeredContent(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xxl,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: FadeSlideIn(
          index: 5,
          child: SectionHeader(
            title: isSearching ? 'Search results' : 'Recent uploads',
          ),
        ),
      ),
    ),
    if (state.isLoading && notes.isEmpty)
      SliverToBoxAdapter(
        child: _centeredContent(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: const Column(
            children: [
              _RecentSkeleton(),
              SizedBox(height: AppSpacing.sm),
              _RecentSkeleton(),
            ],
          ),
        ),
      )
    else if (state.errorMessage != null && notes.isEmpty)
      SliverToBoxAdapter(
        child: _centeredContent(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            title: 'Unable to load notes',
            subtitle: state.errorMessage!,
            actionLabel: 'Retry',
            onAction: () =>
                context.read<DirectoryBloc>().add(const LoadDirectoryHome()),
          ),
        ),
      )
    else if (notes.isEmpty)
      SliverToBoxAdapter(
        child: _centeredContent(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: _buildEmptyNotesState(context, state, isSearching),
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        sliver: SliverList.separated(
          itemCount: notes.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final note = notes[index];
            return _centeredContent(
              child: FadeSlideIn(
                index: index,
                child: NoteCard(
                  note: note,
                  isSaved: savedIds.contains(note.id),
                  showUploadedByYouTag:
                      note.isUserUploaded &&
                      (currentUserId == null ||
                          note.uploaderId == currentUserId),
                  onTap: () => _openNoteDetail(note),
                  onToggleSave: () =>
                      _toggleBookmark(note, savedIds.contains(note.id)),
                ),
              ),
            );
          },
        ),
      ),
  ];
  Widget _buildEmptyNotesState(
    BuildContext context,
    DirectoryState state,
    bool isSearching,
  ) {
    final hasDept = state.activeDepartmentFilter != null;
    final hasCat = state.activeCategoryFilter != null;
    final hasFilters = isSearching || hasDept || hasCat;

    final categoryLabel =
        state.activeCategoryFilter?.label.toLowerCase() ?? 'notes';
    final title = isSearching
        ? 'No matching resources'
        : hasDept
        ? 'No $categoryLabel in ${state.activeDepartmentFilter}'
        : hasCat
        ? 'No $categoryLabel yet'
        : 'No notes uploaded yet';

    final subtitle = hasFilters
        ? 'Try clearing your filters or be the first to upload for this section.'
        : 'Upload lecture notes, slides, or past papers to share with NUML students.';

    return EmptyStateWidget(
      icon: isSearching
          ? Icons.search_off_rounded
          : Icons.folder_off_outlined,
      title: title,
      subtitle: subtitle,
      actionLabel: hasFilters ? 'Clear filters' : 'Upload notes',
      onAction: hasFilters
          ? () {
              final bloc = context.read<DirectoryBloc>();
              if (isSearching) {
                _searchController.clear();
                bloc.add(const SearchNotes(''));
              }
              bloc
                ..add(const FilterByCategory(null))
                ..add(const FilterByDepartment(null));
              setState(() {});
            }
          : () => UploadNoteScreen.open(context),
    );
  }
}

class _StickySearchBarDelegate extends SliverPersistentHeaderDelegate {
  const _StickySearchBarDelegate({
    required this.topPadding,
    required this.backgroundColor,
    required this.borderColor,
    required this.child,
  });

  final double topPadding;
  final Color backgroundColor;
  final Color borderColor;
  final Widget child;

  static const double _barHeight = 68;

  @override
  double get minExtent => _barHeight + topPadding;

  @override
  double get maxExtent => _barHeight + topPadding;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final isPinned = shrinkOffset > 0 || overlapsContent;
    return Material(
      color: backgroundColor,
      elevation: isPinned ? 2 : 0,
      shadowColor: AppColors.black.withValues(alpha: 0.12),
      child: Container(
        padding: EdgeInsets.only(top: topPadding),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isPinned ? borderColor : Colors.transparent,
              width: AppSpacing.borderWidth,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _StickySearchBarDelegate oldDelegate) =>
      topPadding != oldDelegate.topPadding ||
      backgroundColor != oldDelegate.backgroundColor ||
      borderColor != oldDelegate.borderColor ||
      child != oldDelegate.child;
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.onStartLearning,
    required this.onUploadNotes,
    required this.onNotifications,
    required this.onProfile,
  });

  final VoidCallback onStartLearning;
  final VoidCallback onUploadNotes;
  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final heroHeight = (size.height * 0.40).clamp(290.0, 400.0);

    return HeroSection(
      assetPath: 'assets/images/hero_bg.jpg',
      kenBurns: true,
      scrimOpacity: 0.14,
      overlay: AppColors.heroOverlayBright,
      imageAlignment: const Alignment(0.82, 0.0),
      height: heroHeight,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _HeroTopRow(onNotifications: onNotifications, onProfile: onProfile),
          const SizedBox(height: AppSpacing.sm),
          _HeroCopyColumn(
            onStartLearning: onStartLearning,
            onUploadNotes: onUploadNotes,
          ),
        ],
      ),
    );
  }
}

class _HeroCopyColumn extends StatelessWidget {
  const _HeroCopyColumn({
    required this.onStartLearning,
    required this.onUploadNotes,
  });

  final VoidCallback onStartLearning;
  final VoidCallback onUploadNotes;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const SizedBox(height: AppSpacing.xs),
      LayoutBuilder(
        builder: (context, constraints) {
          final fontSize =
              constraints.maxWidth < AppSpacing.compactWidthBreakpoint
              ? 28.0
              : (constraints.maxWidth < 600
                    ? AppTextStyles.compactHeroSize
                    : AppTextStyles.wideHeroSize);
          final textStyle = AppTextStyles.heroDisplay(fontSize);
          return AccentText(
            before: 'Share Notes.\n',
            accent: 'Learn Smarter.',
            style: textStyle,
            accentColor: AppColors.secondaryAccent,
          );
        },
      ),
      const SizedBox(height: AppSpacing.xs),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Text(
          'Past papers, lecture slides and solved notes shared by fellow NUML students.',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: AppColors.textSecondary, height: 1.4),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      _HeroActions(
        onStartLearning: onStartLearning,
        onUploadNotes: onUploadNotes,
      ),
    ],
  );
}

class _HeroTopRow extends StatelessWidget {
  const _HeroTopRow({required this.onNotifications, required this.onProfile});

  final VoidCallback onNotifications;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is Authenticated ? authState.user : null;
    final unreadCount = context.watch<NotificationsCubit>().state.unreadCount;

    return Row(
      children: [
        const NoteNestLogo(size: 36, showWordmark: false, showTagline: false),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'NoteNest',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.textPrimary),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Notifications',
          onPressed: onNotifications,
          icon: Badge(
            backgroundColor: AppColors.primaryAccent,
            isLabelVisible: unreadCount > 0,
            label: Text(unreadCount > 9 ? '9+' : '$unreadCount'),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xxs),
        Tooltip(
          message: 'Open profile menu',
          child: UserAvatar(
            user: user,
            radius: AppSpacing.avatarRadius,
            onTap: onProfile,
          ),
        ),
      ],
    );
  }
}

class _HeroActions extends StatelessWidget {
  const _HeroActions({
    required this.onStartLearning,
    required this.onUploadNotes,
  });

  final VoidCallback onStartLearning;
  final VoidCallback onUploadNotes;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _AccentButton(
          label: 'Start Learning',
          icon: Icons.arrow_forward_rounded,
          onPressed: onStartLearning,
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: onUploadNotes,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(
            'Upload Notes',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.white,
            backgroundColor: AppColors.surface.withValues(alpha: 0.65),
            side: const BorderSide(color: AppColors.border),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          ),
        ),
      ),
    ],
  );
}

class _AccentButton extends StatelessWidget {
  const _AccentButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: AppColors.accentGradient),
      borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
    ),
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
    ),
  );
}

class _FeatureMarquee extends StatefulWidget {
  const _FeatureMarquee();

  @override
  State<_FeatureMarquee> createState() => _FeatureMarqueeState();
}

class _FeatureMarqueeState extends State<_FeatureMarquee>
    with SingleTickerProviderStateMixin {
  static const _items = [
    (Icons.laptop_mac_rounded, 'Access Online', 'Study anywhere'),
    (Icons.menu_book_outlined, 'All Notes', 'Course-wise guides'),
    (Icons.history_edu_outlined, 'Past Papers', 'Exam preparation'),
    (Icons.slideshow_outlined, 'Lecture Slides', 'NUML class decks'),
  ];

  late final ScrollController _scrollController;
  Ticker? _ticker;
  Duration _lastTick = Duration.zero;
  static const double _pixelsPerSecond = 34.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _ticker?.stop();
    } else if (_ticker == null) {
      _ticker = createTicker(_onTick)..start();
    } else if (!_ticker!.isActive) {
      _lastTick = Duration.zero;
      _ticker!.start();
    }
  }

  void _onTick(Duration elapsed) {
    if (!_scrollController.hasClients ||
        !_scrollController.position.hasContentDimensions) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1000000.0;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.25) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    if (maxScroll <= 0) return;

    final nextOffset = _scrollController.offset + (_pixelsPerSecond * dt);
    if (nextOffset >= maxScroll) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.jumpTo(nextOffset);
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        color: AppColors.featureStripBg,
        padding: const EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.xl + AppSpacing.xs,
        ),
        child: SizedBox(
          height: 44,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 40,
            itemBuilder: (context, index) {
              final (icon, title, caption) = _items[index % _items.length];
              return Container(
                margin: const EdgeInsets.only(right: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: AppColors.secondaryAccent, size: 16),
                    const SizedBox(width: AppSpacing.xs),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                        Text(
                          caption,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroSearch extends StatelessWidget {
  const _HeroSearch({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: EdgeInsets.zero,
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'Search notes, courses, authors...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded),
              ),
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    ),
  );
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: AppSpacing.borderWidth,
    height: 44,
    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}

class _OffersSection extends StatefulWidget {
  const _OffersSection({required this.onSelected});

  final ValueChanged<int> onSelected;

  @override
  State<_OffersSection> createState() => _OffersSectionState();
}

class _OffersSectionState extends State<_OffersSection> {
  late final PageController _controller;
  double _page = 0;

  static const _offers = [
    _OfferData(
      number: '01',
      title: 'Notes',
      description: 'Solved notes to clarify every concept.',
      icon: Icons.menu_book_outlined,
      color: AppColors.secondaryAccent,
      graphic: CardGraphicType.notes,
    ),
    _OfferData(
      number: '02',
      title: 'Past Papers',
      description: 'Practice with papers from previous years.',
      icon: Icons.history_edu_outlined,
      color: AppColors.pdf,
      graphic: CardGraphicType.pastPapers,
    ),
    _OfferData(
      number: '03',
      title: 'Lecture Slides',
      description: 'Course slides shared by fellow NUML students.',
      icon: Icons.slideshow_outlined,
      color: AppColors.docx,
      graphic: CardGraphicType.lectureSlides,
    ),
    _OfferData(
      number: '04',
      title: 'Bookmarks',
      description: 'Keep your most useful resources close.',
      icon: Icons.bookmark_border_rounded,
      color: AppColors.markdown,
      graphic: CardGraphicType.saved,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.72)
      ..addListener(_updatePage);
  }

  void _updatePage() {
    if (!_controller.hasClients || !_controller.position.hasContentDimensions) {
      return;
    }
    setState(() => _page = _controller.page ?? 0);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_updatePage)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            title: 'Everything you need to ace your exams',
            accentWord: 'ace your exams',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 156,
          child: PageView.builder(
            controller: _controller,
            itemCount: _offers.length,
            itemBuilder: (context, index) {
              final distance = (_page - index).abs().clamp(0.0, 1.0);
              final scale = 1 - (distance * 0.07);
              return Transform.scale(
                scale: scale,
                child: Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: _OfferCard(
                    data: _offers[index],
                    onTap: () => widget.onSelected(index),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _OfferData {
  const _OfferData({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.graphic,
  });

  final String number;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final CardGraphicType graphic;
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.data, required this.onTap});

  final _OfferData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnimatedPressable(
    semanticLabel: 'Browse ${data.title}',
    borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
    onTap: onTap,
    child: GlassCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Stack(
          children: [
            Positioned.fill(
              child: CardBackdropGraphic(
                type: data.graphic,
                accentColor: data.color,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Text(
                      data.number,
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            color: data.color.withValues(alpha: 0.16),
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: data.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.smallRadius,
                          ),
                        ),
                        child: Icon(data.icon, color: data.color, size: 19),
                      ),
                      const Spacer(),
                      Text(
                        data.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SemesterSection extends StatelessWidget {
  const _SemesterSection({
    required this.semesters,
    required this.onViewAll,
    required this.onSelect,
  });

  final List<SemesterModel> semesters;
  final VoidCallback onViewAll;
  final ValueChanged<SemesterModel> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xxl,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: SectionHeader(title: 'Pick your semester', onViewAll: onViewAll),
      ),
      if (semesters.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: _SemesterSkeleton(),
        )
      else
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: semesters.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) => FadeSlideIn(
              index: index,
              child: SizedBox(
                width: 156,
                child: SemesterCard(
                  semester: semesters[index],
                  onTap: () => onSelect(semesters[index]),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _SemesterSkeleton extends StatelessWidget {
  const _SemesterSkeleton();

  @override
  Widget build(BuildContext context) => const GlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 50, height: 50),
        SizedBox(height: AppSpacing.xl),
        ShimmerBox(width: 140, height: 20),
        SizedBox(height: AppSpacing.sm),
        ShimmerBox(width: 190, height: 14),
      ],
    ),
  );
}

class _RecentSkeleton extends StatelessWidget {
  const _RecentSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(bottom: AppSpacing.sm),
    child: GlassCard(
      child: Row(
        children: [
          ShimmerBox(width: 48, height: 48),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: double.infinity, height: 16),
                SizedBox(height: AppSpacing.sm),
                ShimmerBox(width: 130, height: 12),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CommunitySection extends StatefulWidget {
  const _CommunitySection();

  @override
  State<_CommunitySection> createState() => _CommunitySectionState();
}

class _CommunitySectionState extends State<_CommunitySection> {
  late final PageController _controller;
  Timer? _timer;
  int _currentPage = 0;

  static const _reviews = [
    _ReviewQuote(
      quote: 'The past papers made revision feel much more manageable.',
      name: 'NUML CS Student',
      initials: 'AS',
    ),
    _ReviewQuote(
      quote: 'I found clear notes for a course I was struggling with.',
      name: 'NUML SE Classmate',
      initials: 'AC',
    ),
    _ReviewQuote(
      quote: 'Sharing resources makes the whole NUML batch stronger.',
      name: 'NUML IT Student',
      initials: 'AL',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.86);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(AppMotion.reviewAutoplay, (_) {
        _currentPage = (_currentPage + 1) % _reviews.length;
        if (_controller.hasClients) {
          _controller.animateToPage(
            _currentPage,
            duration: AppMotion.slow,
            curve: AppMotion.emphasized,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xl),
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(title: 'A community that shares'),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 136,
          child: PageView.builder(
            controller: _controller,
            itemCount: _reviews.length,
            itemBuilder: (context, index) =>
                _ReviewCard(review: _reviews[index]),
          ),
        ),
      ],
    ),
  );
}

class _ReviewQuote {
  const _ReviewQuote({
    required this.quote,
    required this.name,
    required this.initials,
  });

  final String quote;
  final String name;
  final String initials;
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final _ReviewQuote review;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.sm),
    child: GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StarRow(),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: Text(
              '“${review.quote}”',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.4,
              ),
            ),
          ),
          Row(
            children: [
              CircleAvatar(
                radius: AppSpacing.avatarRadius,
                backgroundColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                child: Text(
                  review.initials,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  review.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _StarRow extends StatelessWidget {
  const _StarRow();

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      5,
      (_) => const Icon(
        Icons.star_rounded,
        size: 17,
        color: AppColors.secondaryAccent,
      ),
    ),
  );
}

class _DashboardFooter extends StatelessWidget {
  const _DashboardFooter();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.xl,
      AppSpacing.lg,
      AppSpacing.lg,
    ),
    child: Column(
      children: [
        Divider(color: Theme.of(context).colorScheme.outlineVariant),
        const SizedBox(height: AppSpacing.lg),
        const NoteNestLogo(size: 42, showWordmark: true, showTagline: false),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Made for the students of the National University of Modern Languages.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}
