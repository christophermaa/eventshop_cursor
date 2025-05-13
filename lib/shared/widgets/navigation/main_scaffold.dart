import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../models/navigation_destination_model.dart';

/// A responsive scaffold that provides main navigation using BottomNavigationBar
/// for mobile and NavigationRail for larger screens (tablet/desktop).
/// This widget is intended to be used as a ShellRoute in GoRouter.
class MainScaffold extends StatefulWidget {
  /// The widget to display in the body of the Scaffold.
  /// This is typically the current screen navigated to by GoRouter.
  final Widget child;

  const MainScaffold({super.key, required this.child});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  // Define the navigation destinations
  // These would typically come from a shared configuration or constants file.
  final List<NavigationDestinationModel> _destinations = [
    const NavigationDestinationModel(
      label: 'Discovery',
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
      routePath: RouteNames.discovery,
    ),
    const NavigationDestinationModel(
      label: 'Search',
      icon: Icons.search_outlined,
      selectedIcon: Icons.search,
      routePath: RouteNames.search,
    ),
    const NavigationDestinationModel(
      label: 'My Tickets',
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number,
      routePath: RouteNames.userTickets,
    ),
    const NavigationDestinationModel(
      label: 'Messages',
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      routePath: RouteNames.messages, // Future feature
    ),
    const NavigationDestinationModel(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      routePath: RouteNames.userProfile,
    ),
    // Add other primary navigation items here
  ];

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    // Find the index of the destination whose routePath matches the current location.
    // This is a simple match; for nested routes, more sophisticated logic might be needed
    // or rely on GoRouter's ShellRoute managing the state if a TabController-like approach is used.
    for (int i = 0; i < _destinations.length; i++) {
      if (location.startsWith(_destinations[i].routePath)) {
        return i;
      }
    }
    // Default to the first tab if no match is found (e.g. on a sub-route not directly in nav)
    // Or handle this based on specific app logic (e.g. return -1 and don't highlight any tab)
    return 0;
  }

  void _onDestinationSelected(int index, BuildContext context) {
    if (index >= 0 && index < _destinations.length) {
      context.go(_destinations[index].routePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _calculateSelectedIndex(context);
    final ThemeData theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppConstants.mobileBreakpoint) {
          // --- Mobile Layout: Scaffold with BottomNavigationBar ---
          return Scaffold(
            body: widget.child,
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: selectedIndex,
              onTap: (index) => _onDestinationSelected(index, context),
              items: _destinations.map((destination) {
                return BottomNavigationBarItem(
                  icon: Icon(destination.icon),
                  activeIcon: destination.selectedIcon != null ? Icon(destination.selectedIcon) : Icon(destination.icon),
                  label: destination.label,
                );
              }).toList(),
              // Apply theme styles
              type: BottomNavigationBarType.fixed, // Good for 3-5 items
              backgroundColor: theme.colorScheme.surface, // Or surfaceContainer for a slight difference
              selectedItemColor: theme.colorScheme.primary,
              unselectedItemColor: theme.colorScheme.onSurfaceVariant,
              selectedLabelStyle: theme.textTheme.labelSmall,
              unselectedLabelStyle: theme.textTheme.labelSmall,
              // elevation: theme.bottomNavigationBarTheme.elevation ?? 8.0, // If defined in AppTheme
              showUnselectedLabels: true,
            ),
          );
        } else {
          // --- Tablet/Desktop Layout: Scaffold with NavigationRail ---
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (index) => _onDestinationSelected(index, context),
                  labelType: NavigationRailLabelType.selected, 
                  destinations: _destinations.map((destination) {
                    return NavigationRailDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: destination.selectedIcon != null ? Icon(destination.selectedIcon) : Icon(destination.icon),
                      label: Text(destination.label),
                      padding: const EdgeInsets.symmetric(vertical: AppConstants.defaultPadding / 2), // Add some padding
                    );
                  }).toList(),
                  // Apply theme styles
                  backgroundColor: theme.colorScheme.surface, // Or surfaceContainerLowest
                  indicatorColor: theme.colorScheme.primaryContainer, 
                  selectedIconTheme: IconThemeData(color: theme.colorScheme.onPrimaryContainer),
                  unselectedIconTheme: IconThemeData(color: theme.colorScheme.onSurfaceVariant),
                  selectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                  unselectedLabelTextStyle: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  elevation: 4, // Add some elevation
                  extended: constraints.maxWidth >= AppConstants.tabletBreakpoint + 200, 
                  minExtendedWidth: 200, 
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: widget.child),
              ],
            ),
          );
        }
      },
    );
  }
} 