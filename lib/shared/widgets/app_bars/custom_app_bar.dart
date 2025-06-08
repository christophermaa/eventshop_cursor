import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/shared/localization/l10n/app_localizations.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart';
import '../../../core/config/app_constants.dart';
import '../../../core/navigation/route_names.dart';
import '../fields/search_bar_widget.dart'; // Import the new SearchBarWidget

/// An adaptive AppBar that changes layout for mobile vs. tablet/desktop.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? mobileTitleText; // Title for mobile view
  final VoidCallback? onMenuPressed;
  final bool showMobileTitle;
  final bool showBackButton; // Added
  final bool showCartIcon; // Added for cart screen specifically

  const CustomAppBar({
    super.key,
    this.mobileTitleText,
    this.onMenuPressed,
    this.showMobileTitle = true, // Default to true, screen can make it scroll-dependent
    this.showBackButton = false, // Added, default to false
    this.showCartIcon = true, // Added, default to true
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < AppConstants.mobileBreakpoint;
    final l10n = AppLocalizations.of(context);

    Widget titleWidget;
    List<Widget> actions = [];

    // Leading menu button is common
    Widget? leadingWidget; // Changed to nullable
    if (showBackButton) {
      leadingWidget = IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            // Fallback if cannot pop, e.g., navigate to a default parent route
            // This case should be rare if routes are set up hierarchically
            context.go(RouteNames.discovery); 
          }
        },
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      );
    } else {
      leadingWidget = IconButton(
        icon: const Icon(Icons.menu),
        onPressed: onMenuPressed ?? () => Scaffold.of(context).openDrawer(), // Provide default if onMenuPressed is null
        tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      );
    }

    if (isMobile) {
      // --- Mobile Layout ---
      titleWidget = showMobileTitle && mobileTitleText != null
          ? Text(mobileTitleText!)
          : const SizedBox.shrink();
      
      actions.add(
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: l10n.drawerFavorites,
            onPressed: () {
              // TODO: Navigate to Favorites or show message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.drawerFavoritesNotImplemented)),
              );
            },
          ),
        );
        if (showCartIcon) {
          actions.add(
            BlocBuilder<CartBloc, CartState>(
              builder: (context, cartState) {
                final itemCount = cartState.currentCart?.items.length ?? 0;
                return Badge(
                  label: Text(itemCount.toString()),
                  isLabelVisible: itemCount > 0,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    tooltip: l10n.drawerCart,
                    onPressed: () {
                      context.go(RouteNames.bookingCart);
                    },
                  ),
                );
              },
            ),
          );
        }
    } else {
      // --- Tablet/Desktop Layout ---
      titleWidget = Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.defaultPadding),
            child: Text(AppConstants.appName, style: theme.textTheme.titleMedium),
          ),
          const Expanded(
            child: Center(
              child: SizedBox(
                width: 400, // Constrain search bar width
                height: 35, // Constrain search bar height
                child: SearchBarWidget(
                ),
              ),
            ),
          ),
        ],
      );

      actions.addAll([
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            tooltip: l10n.drawerMessages,
            onPressed: () => context.go(RouteNames.messages),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: l10n.drawerProfile,
            onPressed: () => context.go(RouteNames.userProfile),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: l10n.drawerFavorites,
            onPressed: () {
               ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.drawerFavoritesNotImplemented)),
              );
            },
          ),
        ]);
        if (showCartIcon) {
          actions.add(
            BlocBuilder<CartBloc, CartState>(
              builder: (context, cartState) {
                final itemCount = cartState.currentCart?.items.length ?? 0;
                return Badge(
                  label: Text(itemCount.toString()),
                  isLabelVisible: itemCount > 0,
                  child: IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined),
                    tooltip: l10n.drawerCart,
                    onPressed: () {
                      context.go(RouteNames.bookingCart);
                    },
                  ),
                );
              },
            ),
          );
        }
    }

    return AppBar(
      leading: leadingWidget, // Use the determined leading widget
      title: titleWidget,
      centerTitle: isMobile ? true : false, // Center title on mobile, start on desktop for search bar
      actions: actions,
      backgroundColor: theme.appBarTheme.backgroundColor ?? theme.colorScheme.surface,
      foregroundColor: theme.appBarTheme.foregroundColor ?? theme.colorScheme.onSurface,
      elevation: theme.appBarTheme.elevation ?? (isMobile ? 0 : 1),
      scrolledUnderElevation: theme.appBarTheme.scrolledUnderElevation,
      surfaceTintColor: theme.appBarTheme.surfaceTintColor,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
} 