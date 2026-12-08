import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/note_model.dart';
import '../../data/models/semester_model.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/directory/directory_state.dart';
import '../../logic/auth/auth_cubit.dart';
import '../../logic/auth/auth_state.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_event.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/common/accent_text.dart';
import '../widgets/common/animated_pressable.dart';
import '../widgets/common/backdrop_image.dart';
import '../widgets/common/badge_pill.dart';
import '../widgets/common/fade_slide_in.dart';
import '../widgets/common/glass_card.dart';
import '../widgets/common/section_header.dart';
import '../widgets/common/shimmer_box.dart';
import '../widgets/common/stat_tile.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/note_card.dart';
import '../widgets/notenest_logo.dart';
import '../widgets/semester_card.dart';
import 'note_detail_screen.dart';
import 'profile_screen.dart';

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

    return RefreshIndicator(
      onRefresh: () async =>
          context.read<DirectoryBloc>().add(const LoadDirectoryHome()),
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(child: _hero(context)),
          SliverToBoxAdapter(
            child: _stats(context, directoryState, savedState),
          ),
          SliverToBoxAdapter(child: _categoryFilter(context, directoryState)),
          SliverToBoxAdapter(child: _offers(context)),
          SliverToBoxAdapter(child: _semesterSection(context, directoryState)),
          ..._recentUploads(
            context,
            directoryState,
            notes,
            savedIds,
            isSearching,
          ),
          SliverToBoxAdapter(child: const _CommunitySection()),
          SliverToBoxAdapter(child: const _DashboardFooter()),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) => _DashboardHero(
    searchController: _searchController,
    onSearchChanged: (value) =>
        context.read<DirectoryBloc>().add(SearchNotes(value)),
    onClearSearch: () {
      _searchController.clear();
      context.read<DirectoryBloc>().add(const SearchNotes(''));
    },
    onStartLearning: widget.onOpenDirectoryTab,
    onProfile: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileScreen(onOpenSavedTab: widget.onOpenSavedTab),
      ),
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
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: StatTile(
                value: savedCount,
                label: 'Saved',
                icon: Icons.bookmark_border_rounded,
                compact: true,
              ),
            ),
            const _StatDivider(),
            Expanded(
              child: StatTile(
                value: papers,
                label: 'Past Papers',
                icon: Icons.history_edu_outlined,
                compact: true,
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
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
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

  List<Widget> _recentUploads(
    BuildContext context,
    DirectoryState state,
    List<NoteModel> notes,
    Set<String> savedIds,
    bool isSearching,
  ) => [
    SliverToBoxAdapter(
      child: FadeSlideIn(
        index: 5,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xxl,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: SectionHeader(
            eyebrow: 'Fresh from the NUML community',
            title: isSearching ? 'Search results' : 'Recent uploads',
            subtitle: isSearching
                ? '${notes.length} resources found'
                : 'Notes and resources shared by NUML students.',
          ),
        ),
      ),
    ),
    if (state.isLoading && notes.isEmpty)
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        sliver: SliverList.list(
          children: const [
            _RecentSkeleton(),
            SizedBox(height: AppSpacing.sm),
            _RecentSkeleton(),
          ],
        ),
      )
    else if (state.errorMessage != null && notes.isEmpty)
      SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: 'Unable to load notes',
          subtitle: state.errorMessage!,
          actionLabel: 'Retry',
          onAction: () =>
              context.read<DirectoryBloc>().add(const LoadDirectoryHome()),
        ),
      )
    else if (notes.isEmpty)
      SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyStateWidget(
          icon: Icons.search_off_rounded,
          title: isSearching ? 'No matching notes' : 'No recent notes yet',
          subtitle: isSearching
              ? 'Try another keyword, course code, or author.'
              : 'New study resources will show up here.',
        ),
      )
    else
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        sliver: SliverList.separated(
          itemCount: notes.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final note = notes[index];
            return FadeSlideIn(
              index: index,
              child: NoteCard(
                note: note,
                isSaved: savedIds.contains(note.id),
                onTap: () => _openNoteDetail(note),
                onToggleSave: () =>
                    context.read<SavedBloc>().add(ToggleSaveNote(note)),
              ),
            );
          },
        ),
      ),
  ];
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onStartLearning,
    required this.onProfile,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onStartLearning;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = (screenHeight * 0.68).clamp(500.0, 600.0);
    return SizedBox(
      height: heroHeight + 48,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            right: 0,
            height: heroHeight,
            child: BackdropImage(
              assetPath: 'assets/images/hero_bg.jpg',
              kenBurns: true,
              scrimOpacity: 0.32,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: _HeroCopy(
                    onStartLearning: onStartLearning,
                    onProfile: onProfile,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: 0,
            child: _HeroSearch(
              controller: searchController,
              onChanged: onSearchChanged,
              onClear: onClearSearch,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.onStartLearning, required this.onProfile});

  final VoidCallback onStartLearning;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _HeroTopRow(onProfile: onProfile),
      const SizedBox(height: AppSpacing.xl),
      const BadgePill(label: 'Exclusively for NUML students'),
      const SizedBox(height: AppSpacing.lg),
      Text(
        'Discover Academic Notes',
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: AppColors.secondaryAccent, letterSpacing: 1.1),
      ),
      const SizedBox(height: AppSpacing.sm),
      LayoutBuilder(
        builder: (context, constraints) {
          final fontSize =
              constraints.maxWidth < AppSpacing.compactWidthBreakpoint
              ? AppTextStyles.compactHeroSize
              : AppTextStyles.wideHeroSize;
          final textStyle = Theme.of(context).textTheme.displaySmall
              ?.copyWith(fontSize: fontSize, height: 1.05);
          return AccentText(
            before: 'Share Notes.\n',
            accent: 'Learn Smarter.',
            style: textStyle,
            accentColor: AppColors.secondaryAccent,
          );
        },
      ),
      const SizedBox(height: AppSpacing.md),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Text(
          'Past papers, lecture slides and solved notes shared by fellow NUML students.',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.textSecondary, height: 1.45),
        ),
      ),
      const Spacer(),
      _HeroActions(onStartLearning: onStartLearning),
    ],
  );
}

class _HeroTopRow extends StatelessWidget {
  const _HeroTopRow({required this.onProfile});

  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final userName = authState is Authenticated ? authState.user.fullName : '';
    final initials = userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return Row(
      children: [
        const NoteNestLogo(size: 38, showWordmark: false, showTagline: false),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'NoteNest',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.textPrimary),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Open profile',
          onPressed: onProfile,
          icon: CircleAvatar(
            radius: AppSpacing.avatarRadius,
            backgroundColor: AppColors.surfaceElevated,
            child: Text(
              initials.isEmpty ? 'NU' : initials,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroActions extends StatelessWidget {
  const _HeroActions({required this.onStartLearning});

  final VoidCallback onStartLearning;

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
    blur: true,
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
    color: AppColors.border,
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
    ),
    _OfferData(
      number: '02',
      title: 'Past Papers',
      description: 'Practice with papers from previous years.',
      icon: Icons.history_edu_outlined,
      color: AppColors.pdf,
    ),
    _OfferData(
      number: '03',
      title: 'Lecture Slides',
      description: 'Course slides shared by fellow NUML students.',
      icon: Icons.slideshow_outlined,
      color: AppColors.docx,
    ),
    _OfferData(
      number: '04',
      title: 'Bookmarks',
      description: 'Keep your most useful resources close.',
      icon: Icons.bookmark_border_rounded,
      color: AppColors.markdown,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.82)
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
    padding: const EdgeInsets.only(top: AppSpacing.xxl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            eyebrow: "What you'll find",
            title: 'Everything you need to ace your exams',
            accentWord: 'ace your exams',
            subtitle: 'Four resource types, shared by fellow NUML students.',
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 220,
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
  });

  final String number;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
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
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Text(
              data.number,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: data.color.withValues(alpha: 0.13),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(AppSpacing.buttonRadius),
                ),
                child: Icon(data.icon, color: data.color),
              ),
              const Spacer(),
              Text(data.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                data.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColors.secondaryAccent,
              ),
            ],
          ),
        ],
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
        child: SectionHeader(
          eyebrow: 'Browse subjects',
          title: 'Pick your semester',
          subtitle: 'Find class notes and resources by course.',
          onViewAll: onViewAll,
        ),
      ),
      if (semesters.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: _SemesterSkeleton(),
        )
      else
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            itemCount: semesters.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) => FadeSlideIn(
              index: index,
              child: SizedBox(
                width: 235,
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
      name: 'Sample learner',
      initials: 'AS',
    ),
    _ReviewQuote(
      quote: 'I found clear notes for a course I was struggling with.',
      name: 'Sample classmate',
      initials: 'AC',
    ),
    _ReviewQuote(
      quote: 'Sharing resources makes the whole class stronger.',
      name: 'Sample student',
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
    padding: const EdgeInsets.only(top: AppSpacing.xxl),
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: SectionHeader(
            eyebrow: 'Example student feedback',
            title: 'A community that shares',
            subtitle: 'Illustrative quotes, not published reviews.',
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 172,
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
      AppSpacing.xxl,
      AppSpacing.lg,
      AppSpacing.xxl,
    ),
    child: Column(
      children: [
        const Divider(color: AppColors.border),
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
