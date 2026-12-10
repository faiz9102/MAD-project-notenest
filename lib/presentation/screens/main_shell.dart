import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';
import '../../logic/directory/directory_bloc.dart';
import '../../logic/directory/directory_event.dart';
import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_state.dart';
import '../widgets/common/app_snackbar.dart';
import 'directory_screen.dart';
import 'explore_screen.dart';
import 'saved_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  DateTime? _lastBackPressed;
  late final List<AnimationController> _tabAnimations;

  @override
  void initState() {
    super.initState();
    _tabAnimations = List.generate(
      3,
      (index) => AnimationController(
        vsync: this,
        duration: AppMotion.normal,
        value: index == 0 ? 1 : 0,
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in _tabAnimations) {
      controller.dispose();
    }
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;
    final previousIndex = _selectedIndex;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _selectedIndex = index;
      if (reduceMotion) {
        for (var item = 0; item < _tabAnimations.length; item++) {
          _tabAnimations[item].value = item == index ? 1 : 0;
        }
      } else {
        _tabAnimations[previousIndex].reverse();
        _tabAnimations[index].forward(from: 0);
      }
    });
  }

  void _openExplore() => _selectTab(0);
  void _openDirectory() => _selectTab(1);
  void _openSaved() => _selectTab(2);

  void _handleSystemBack() {
    if (_selectedIndex == 1) {
      final dirState = context.read<DirectoryBloc>().state;
      if (dirState.selectedSemester != null) {
        context.read<DirectoryBloc>().add(const NavigateBackInDirectory());
        return;
      }
      _openExplore();
      return;
    }

    if (_selectedIndex == 2) {
      _openExplore();
      return;
    }

    // Explore tab (root): require double back press within 2 seconds.
    final now = DateTime.now();
    if (_lastBackPressed == null ||
        now.difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = now;
      AppSnackBar.info(context, 'Press back again to exit');
      return;
    }
    SystemNavigator.pop();
  }

  List<Widget> _pages() => [
    ExploreScreen(
      onOpenDirectoryTab: _openDirectory,
      onOpenSavedTab: _openSaved,
    ),
    DirectoryScreen(onBackToExplore: _openExplore),
    SavedScreen(
      onBrowseDirectory: _openDirectory,
      onBackToExplore: _openExplore,
    ),
  ];

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _handleSystemBack();
    },
    child: Scaffold(
      body: _buildTabStack(),
      bottomNavigationBar: BlocBuilder<SavedBloc, SavedState>(
        builder: (context, state) => _buildNavigationBar(context, state),
      ),
    ),
  );

  Widget _buildTabStack() {
    final pages = _pages();
    return Stack(
      fit: StackFit.expand,
      children: List.generate(
        pages.length,
        (index) => _TabLayer(
          controller: _tabAnimations[index],
          active: index == _selectedIndex,
          child: pages[index],
        ),
      ),
    );
  }

  Widget _buildNavigationBar(BuildContext context, SavedState state) {
    final savedCount = state is SavedLoaded ? state.notes.length : 0;
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Container(
            margin: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              0,
              AppSpacing.sm,
              AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.navigationRadius),
              border: Border.all(
                color: colors.outlineVariant,
                width: AppSpacing.borderWidth,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? AppColors.black : AppColors.primaryAccent)
                      .withValues(alpha: isDark ? 0.35 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: [
                NavigationDestination(
                  icon: _SwapIcon(
                    selected: _selectedIndex == 0,
                    outline: Icons.explore_outlined,
                    filled: Icons.explore_rounded,
                  ),
                  selectedIcon: _SwapIcon(
                    selected: true,
                    outline: Icons.explore_outlined,
                    filled: Icons.explore_rounded,
                  ),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: _SwapIcon(
                    selected: _selectedIndex == 1,
                    outline: Icons.folder_outlined,
                    filled: Icons.folder_rounded,
                  ),
                  selectedIcon: _SwapIcon(
                    selected: true,
                    outline: Icons.folder_outlined,
                    filled: Icons.folder_rounded,
                  ),
                  label: 'Directory',
                ),
                NavigationDestination(
                  icon: Badge(
                    backgroundColor: AppColors.primaryAccent,
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: _SwapIcon(
                      selected: _selectedIndex == 2,
                      outline: Icons.bookmark_border_rounded,
                      filled: Icons.bookmark_rounded,
                    ),
                  ),
                  selectedIcon: Badge(
                    backgroundColor: AppColors.primaryAccent,
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: const Icon(Icons.bookmark_rounded),
                  ),
                  label: 'Saved',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabLayer extends StatelessWidget {
  const _TabLayer({
    required this.controller,
    required this.active,
    required this.child,
  });

  final AnimationController controller;
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    builder: (context, _) {
      final visible = active || controller.value > 0;
      return Offstage(
        offstage: !visible,
        child: IgnorePointer(
          ignoring: !active,
          child: Opacity(
            opacity: controller.value,
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - controller.value)),
              child: child,
            ),
          ),
        ),
      );
    },
  );
}

class _SwapIcon extends StatelessWidget {
  const _SwapIcon({
    required this.selected,
    required this.outline,
    required this.filled,
  });

  final bool selected;
  final IconData outline;
  final IconData filled;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.fast,
    transitionBuilder: (child, animation) =>
        ScaleTransition(scale: animation, child: child),
    child: Icon(
      selected ? filled : outline,
      key: ValueKey(selected),
      color: selected ? Theme.of(context).colorScheme.primary : null,
    ),
  );
}
