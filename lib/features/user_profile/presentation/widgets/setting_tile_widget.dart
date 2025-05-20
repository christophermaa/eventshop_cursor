import 'package:flutter/material.dart';

/// A versatile widget representing a single setting item in a list.
/// Typically used within a [SettingsGroupWidget].
///
/// It can display a title, subtitle, leading icon, and a trailing widget
/// (e.g., a [Switch], [DropdownButton], or an arrow icon for navigation).
class SettingTileWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leadingIcon;
  final Widget? trailingWidget;
  final VoidCallback? onTap;
  final bool enabled;

  const SettingTileWidget({
    super.key,
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.trailingWidget,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Determine if the tile should be interactive based on its own enabled state
    // AND whether it has an onTap or an interactive trailing widget like a Switch.
    bool isEffectivelyEnabled = enabled;
    if (trailingWidget is Switch) {
      // If it's a Switch, its own onChanged callback determines its interactivity primarily.
      // The tile's onTap is usually null or secondary if a Switch is present.
      // So, SettingTileWidget.enabled would control the visual state (greying out).
    } else if (onTap == null) {
      // If no onTap and not an interactive widget like Switch, it's not effectively clickable via onTap.
      // However, a non-interactive trailing widget might still be present.
    }

    // For visual styling (greying out), rely on the ListTile.enabled property which we'll set.

    return ListTile(
      leading: leadingIcon != null
          ? IconTheme(
              data: IconThemeData(
                color: enabled 
                    ? theme.colorScheme.primary 
                    : theme.disabledColor,
                size: 24, // Standard size for leading icons
              ),
              child: leadingIcon!,
            )
          : null,
      title: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: enabled ? theme.textTheme.titleMedium?.color : theme.disabledColor,
          // fontWeight: FontWeight.w500, // Using default weight from bodyLarge or explicitly define if needed
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(
                color: enabled 
                    ? theme.textTheme.bodySmall?.color 
                    : theme.disabledColor.withOpacity(0.7),
              ),
            )
          : null,
      trailing: trailingWidget,
      onTap: enabled ? onTap : null, // onTap is directly controlled by the 'enabled' prop
      enabled: enabled, // This affects the visual state (e.g., opacity) and some interactions
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4.0), // Changed horizontal to 0
      dense: subtitle == null, // Make tile denser if no subtitle
      hoverColor: enabled ? theme.hoverColor : Colors.transparent, // No hover if disabled
      focusColor: enabled ? theme.focusColor : Colors.transparent, // No focus indication if disabled
    );
  }
} 