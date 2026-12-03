import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/saved/saved_bloc.dart';
import '../../logic/saved/saved_state.dart';
import 'directory_screen.dart';
import 'explore_screen.dart';
import 'saved_screen.dart';

/// Root navigation shell with Material 3 bottom NavigationBar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _goToDirectory() {
    setState(() => _selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          ExploreScreen(onOpenDirectoryTab: _goToDirectory),
          const DirectoryScreen(),
          SavedScreen(onBrowseDirectory: _goToDirectory),
        ],
      ),
      bottomNavigationBar: BlocBuilder<SavedBloc, SavedState>(
        builder: (context, savedState) {
          final savedCount =
              savedState is SavedLoaded ? savedState.notes.length : 0;

          return NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore_rounded),
                label: 'Explore',
              ),
              const NavigationDestination(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder_rounded),
                label: 'Directory',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  child: const Icon(Icons.bookmark_border_rounded),
                ),
                selectedIcon: Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  child: const Icon(Icons.bookmark_rounded),
                ),
                label: 'Saved',
              ),
            ],
          );
        },
      ),
    );
  }
}
