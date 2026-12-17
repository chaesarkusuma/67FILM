import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/home/home_cubit.dart';
import '../../core/theme/reelplay_theme.dart';
import '../../model/movie_summary.dart';
import '../widgets/glass_widgets.dart';
import 'activity_screen.dart';
import 'home_screen.dart';
import 'my_box_screen.dart';
import 'search_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            onSearchTap: () => setState(() => _currentIndex = 1),
            onActivityTap: () => setState(() => _currentIndex = 2),
          ),
          const SearchScreen(),
          const ActivityScreen(),
          const MyBoxScreen(),
        ],
      ),
      bottomNavigationBar: _FloatingGlassBottomBar(
        currentIndex: _currentIndex,
        onSelectTab: (index) => setState(() => _currentIndex = index),
        onAddTap: () {
          final homeState = context.read<HomeCubit>().state;
          final movies = <MovieSummary>[
            ...homeState.nowPlaying,
            ...homeState.popular,
            ...homeState.topRated,
          ];
          showQuickLogSheet(context, movies);
        },
      ),
    );
  }
}

class _FloatingGlassBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onAddTap;

  const _FloatingGlassBottomBar({
    required this.currentIndex,
    required this.onSelectTab,
    required this.onAddTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.55),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(36),
            blurSigma: 24,
            fillColor: ReelPlayTheme.glassDarkFill,
            borderColor: Colors.white.withValues(alpha: 0.14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: 'Home',
                    isActive: currentIndex == 0,
                    onTap: () => onSelectTab(0),
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.search_rounded,
                    activeIcon: Icons.search_rounded,
                    label: 'Search',
                    isActive: currentIndex == 1,
                    onTap: () => onSelectTab(1),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    elevation: 2,
                    child: InkWell(
                      onTap: onAddTap,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.add_rounded,
                          color: ReelPlayTheme.background,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.notifications_none_rounded,
                    activeIcon: Icons.notifications_rounded,
                    label: 'Activity',
                    isActive: currentIndex == 2,
                    onTap: () => onSelectTab(2),
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2_rounded,
                    label: 'My box',
                    isActive: currentIndex == 3,
                    onTap: () => onSelectTab(3),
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

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.white.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? Colors.white : ReelPlayTheme.textSecondary,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive ? Colors.white : ReelPlayTheme.textSecondary,
                fontSize: 10.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
