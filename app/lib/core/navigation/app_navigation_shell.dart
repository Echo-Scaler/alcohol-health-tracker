import 'package:alcohol_health_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

/// 2026 Warm Editorial Floating Pill Dock navigation shell.
///
/// Preserves tab state via GoRouter StatefulShellRoute.indexedStack with
/// >= 48dp touch targets, concentric pill geometry, and subtle ambient depth.
class AppNavigationShell extends StatelessWidget {
  const AppNavigationShell({
    required this.navigationShell,
    super.key,
  });

  final StatefulNavigationShell navigationShell;

  static const List<_DockDestination> _destinations = [
    _DockDestination(
      key: Key('nav_tab_home'),
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _DockDestination(
      key: Key('nav_tab_history'),
      label: 'History',
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart_rounded,
    ),
    _DockDestination(
      key: Key('nav_tab_profile'),
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  void _onDestinationSelected(int index) {
    HapticFeedback.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dockSurface = isDark
        ? AppColors.darkSurface.withValues(alpha: 0.96)
        : AppColors.lightSurface.withValues(alpha: 0.96);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final activeColor = isDark
        ? AppColors.primaryBotanicalLight
        : AppColors.primaryBotanical;
    final inactiveColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            12,
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Container(
                key: const Key('app_bottom_navigation_bar'),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: dockSurface,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(color: borderColor, width: 1),
                  boxShadow: isDark
                      ? const [
                          BoxShadow(
                            color: Color(0x55000000),
                            blurRadius: 24,
                            offset: Offset(0, 10),
                          ),
                        ]
                      : const [
                          BoxShadow(
                            color: Color(0x14141B17),
                            blurRadius: 24,
                            offset: Offset(0, 10),
                          ),
                          BoxShadow(
                            color: Color(0x08141B17),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                ),
                child: Row(
                  children: _destinations.asMap().entries.map((entry) {
                    final index = entry.key;
                    final dest = entry.value;
                    final isSelected = navigationShell.currentIndex == index;

                    return Expanded(
                      child: Semantics(
                        selected: isSelected,
                        button: true,
                        label: dest.label,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: dest.key,
                            onTap: () => _onDestinationSelected(index),
                            borderRadius: BorderRadius.circular(22),
                            child: AnimatedContainer(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              constraints: const BoxConstraints(minHeight: 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? activeColor.withValues(
                                        alpha: isDark ? 0.20 : 0.12,
                                      )
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isSelected ? dest.selectedIcon : dest.icon,
                                    size: 20,
                                    color:
                                        isSelected ? activeColor : inactiveColor,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      dest.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? activeColor
                                            : inactiveColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockDestination {
  const _DockDestination({
    required this.key,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final Key key;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
