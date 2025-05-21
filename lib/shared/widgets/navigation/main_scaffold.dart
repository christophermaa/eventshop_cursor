import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/shared/localization/l10n/app_localizations.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../models/navigation_destination_model.dart';
import './app_drawer.dart'; // Import the AppDrawer

/// Provides access to the MainScaffold's state, specifically for
/// opening the drawer.
class MainScaffoldAccess extends InheritedWidget {
  final _MainScaffoldState _state;

  const MainScaffoldAccess({
    super.key,
    required _MainScaffoldState state,
    required super.child,
  }) : _state = state;

  /// Allows descendant widgets to request opening the drawer.
  void openDrawer() => _state.openAppDrawer();

  static MainScaffoldAccess? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<MainScaffoldAccess>();
  }

  @override
  bool updateShouldNotify(MainScaffoldAccess oldWidget) {
    // Only notify if the state instance itself changes, which is rare for this setup.
    // Drawer open/close state is managed by ScaffoldState, not directly here.
    return oldWidget._state != _state;
  }
}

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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Define the navigation destinations
  // These would typically come from a shared configuration or constants file.
  List<NavigationDestinationModel> _getDestinations(AppLocalizations l10n) => [
    NavigationDestinationModel(
      label: l10n.drawerDiscovery, // Reusing drawer key
      icon: Icons.explore_outlined,
      selectedIcon: Icons.explore,
      routePath: RouteNames.discovery,
    ),
    NavigationDestinationModel(
      label: l10n.drawerSearch, // Reusing drawer key
      icon: Icons.search_outlined,
      selectedIcon: Icons.search,
      routePath: RouteNames.search,
    ),
    NavigationDestinationModel(
      label: l10n.drawerMyTickets, // Reusing drawer key
      icon: Icons.confirmation_number_outlined,
      selectedIcon: Icons.confirmation_number,
      routePath: RouteNames.userTickets,
    ),
    NavigationDestinationModel(
      label: l10n.drawerMessages, // Reusing drawer key
      icon: Icons.chat_bubble_outline,
      selectedIcon: Icons.chat_bubble,
      routePath: RouteNames.messages, // Future feature
    ),
    NavigationDestinationModel(
      label: l10n.drawerProfile, // Reusing drawer key
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      routePath: RouteNames.userProfile,
    ),
    // Add other primary navigation items here
  ];

  void openAppDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    final l10n = AppLocalizations.of(context); // Get l10n here if needed for comparison, or pass destinations
    final destinations = _getDestinations(l10n); // Get localized destinations
    // Find the index of the destination whose routePath matches the current location.
    // This is a simple match; for nested routes, more sophisticated logic might be needed
    // or rely on GoRouter's ShellRoute managing the state if a TabController-like approach is used.
    for (int i = 0; i < destinations.length; i++) {
      if (location.startsWith(destinations[i].routePath)) {
        return i;
      }
    }
    // Default to the first tab if no match is found (e.g. on a sub-route not directly in nav)
    // Or handle this based on specific app logic (e.g. return -1 and don't highlight any tab)
    return 0;
  }

  void _onDestinationSelected(int index, BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = _getDestinations(l10n);
    if (index >= 0 && index < destinations.length) {
      context.go(destinations[index].routePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _calculateSelectedIndex(context);
    final ThemeData theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final l10n = AppLocalizations.of(context);
    final destinations = _getDestinations(l10n);

    Widget? bottomNavBar;

    if (screenWidth < AppConstants.mobileBreakpoint) {
      // --- Mobile Layout: Show BottomNavigationBar ---
      bottomNavBar = BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => _onDestinationSelected(index, context),
        items: destinations.map((d) => BottomNavigationBarItem(
          icon: Icon(d.icon),
          activeIcon: d.selectedIcon != null ? Icon(d.selectedIcon) : Icon(d.icon),
          label: d.label, // Already localized from _getDestinations
        )).toList(),
        type: BottomNavigationBarType.fixed,
        backgroundColor: theme.colorScheme.surface,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: theme.colorScheme.onSurfaceVariant,
        selectedLabelStyle: theme.textTheme.labelSmall,
        unselectedLabelStyle: theme.textTheme.labelSmall,
        showUnselectedLabels: true,
      );
    } else {
      // --- Tablet/Desktop Layout: BottomNavigationBar is hidden ---
      bottomNavBar = null;
    }

    return MainScaffoldAccess(
      state: this,
      child: Scaffold(
        key: _scaffoldKey, // Key for opening the drawer
        // AppBar is now expected to be part of the child screens using the new CustomAppBar
        body: widget.child, // The screen content from GoRouter
        drawer: const AppDrawer(), // Assign the AppDrawer
        bottomNavigationBar: bottomNavBar,
      ),
    );
  }
} 