import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../../../features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart';

/// The main application drawer providing navigation links.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
            ),
            child: Text(
              AppConstants.appName,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.explore_outlined,
            text: 'Discovery',
            routeName: RouteNames.discovery,
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.search_outlined,
            text: 'Search',
            routeName: RouteNames.search,
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.confirmation_number_outlined,
            text: 'My Tickets',
            routeName: RouteNames.userTickets,
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.chat_bubble_outline,
            text: 'Messages',
            routeName: RouteNames.messages,
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.favorite_border,
            text: 'Favorites',
            // TODO: Add actual route name for Favorites when created
            routeName: '/', // Placeholder
            onTapExtra: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Favorites screen not implemented yet.')),
            ),
          ),
          const Divider(),
          _buildDrawerItem(
            context: context,
            icon: Icons.person_outline,
            text: 'Profile',
            routeName: RouteNames.userProfile,
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.settings_outlined,
            text: 'Settings',
            routeName: RouteNames.accountSettings,
          ),
          _buildDrawerItem(
            context: context,
            icon: Icons.shopping_cart_outlined,
            text: 'Cart',
            routeName: RouteNames.bookingCart,
          ),
          // TODO: Add Login/Logout or other relevant items based on auth state
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state.status == AuthStatus.unauthenticated) {
                return _buildDrawerItem(
                  context: context,
                  icon: Icons.login,
                  text: 'Login / Sign Up',
                  routeName: RouteNames.login,
                );
              } else if (state.status == AuthStatus.authenticated || state.status == AuthStatus.needsOnboarding) {
                // Placeholder for Logout
                return _buildDrawerItem(
                  context: context,
                  icon: Icons.logout,
                  text: 'Logout',
                  routeName: '/', // Placeholder, should trigger logout action
                  onTapExtra: () {
                    // Trigger logout
                    context.read<AuthBloc>().add(AuthSignOutRequested());
                    // Optionally show a snackbar or navigate after logout
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Logged out successfully.')),
                    );
                     context.go(RouteNames.discovery); // Navigate to a public route
                  },
                );
              }
              return const SizedBox.shrink(); // Should not happen if states are handled
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String text,
    required String routeName,
    VoidCallback? onTapExtra, // For actions other than navigation or before navigation
  }) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    final bool isSelected = currentRoute == routeName;

    return ListTile(
      leading: Icon(icon, color: isSelected ? Theme.of(context).colorScheme.primary : null),
      title: Text(text, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onTap: () {
        Navigator.pop(context); // Close the drawer
        if (onTapExtra != null) {
          onTapExtra();
        } else {
          context.go(routeName);
        }
      },
    );
  }
} 