import 'package:flutter/material.dart';

/// A custom AppBar widget that can be used across different screens.
/// It applies Material 3 design principles and uses the app's theme.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? titleText;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final Color? backgroundColor;
  final Color? foregroundColor; // For icons and title text
  final double? elevation;
  final double? scrolledUnderElevation; // M3 specific for elevation on scroll

  const CustomAppBar({
    super.key,
    this.titleText,
    this.titleWidget,
    this.actions,
    this.leading,
    this.centerTitle = false, // Default for Material 3 is often false (start-aligned)
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.scrolledUnderElevation,
  }) : assert(titleText == null || titleWidget == null, 'Cannot provide both titleText and titleWidget.');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTheme = theme.appBarTheme;

    return AppBar(
      title: titleWidget ?? (titleText != null ? Text(titleText!) : null),
      actions: actions,
      leading: leading,
      centerTitle: centerTitle,
      backgroundColor: backgroundColor ?? appBarTheme.backgroundColor ?? theme.colorScheme.surface,
      foregroundColor: foregroundColor ?? appBarTheme.foregroundColor ?? theme.colorScheme.onSurface,
      elevation: elevation ?? appBarTheme.elevation ?? 0,
      scrolledUnderElevation: scrolledUnderElevation ?? appBarTheme.scrolledUnderElevation ?? 0.5,
      surfaceTintColor: appBarTheme.surfaceTintColor ?? theme.colorScheme.surfaceTint, // Important for M3
      // Ensure other properties from appBarTheme are considered if needed
      // titleTextStyle: appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge?.copyWith(color: foregroundColor ?? appBarTheme.foregroundColor ?? theme.colorScheme.onSurface),
      // iconTheme: appBarTheme.iconTheme ?? IconThemeData(color: foregroundColor ?? appBarTheme.foregroundColor ?? theme.colorScheme.onSurface),
      // actionsIconTheme: appBarTheme.actionsIconTheme ?? IconThemeData(color: foregroundColor ?? appBarTheme.foregroundColor ?? theme.colorScheme.onSurface),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
} 