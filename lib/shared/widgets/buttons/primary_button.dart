import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

/// A standardized primary button for the application.
/// Uses ElevatedButton with styling from AppTheme.
class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isLoading;
  final bool stretch;
  final bool isDestructive;
  final Color? iconColor;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isLoading = false,
    this.stretch = false, // If true, button tries to take full width
    this.isDestructive = false, // Default to false
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AppSpacing spacing = theme.extension<AppSpacing>()!;
    final ButtonStyle? effectiveStyle = theme.elevatedButtonTheme.style?.copyWith(
      backgroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.disabled)) {
          return (isDestructive ? theme.colorScheme.error : backgroundColor ?? theme.colorScheme.primary).withOpacity(0.5);
        }
        return isDestructive ? theme.colorScheme.error : backgroundColor ?? theme.elevatedButtonTheme.style?.backgroundColor?.resolve(states);
      }),
      foregroundColor: MaterialStateProperty.resolveWith<Color?>((states) {
         if (states.contains(MaterialState.disabled)) {
          return (isDestructive ? theme.colorScheme.onError : foregroundColor ?? theme.colorScheme.onPrimary).withOpacity(0.5);
        }
        return isDestructive ? theme.colorScheme.onError : foregroundColor ?? theme.elevatedButtonTheme.style?.foregroundColor?.resolve(states);
      }),
      padding: MaterialStateProperty.all(
        EdgeInsets.symmetric(horizontal: spacing.xl, vertical: spacing.l),
      ),
      minimumSize: stretch ? MaterialStateProperty.all(const Size(double.infinity, 0)) : null,
    );

    Widget buttonContent;
    if (isLoading) {
      buttonContent = SizedBox(
        width: spacing.iconSizeMedium, // Consistent size with icon
        height: spacing.iconSizeMedium,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(
            isDestructive ? theme.colorScheme.onError : (foregroundColor ?? theme.colorScheme.onPrimary),
          ),
        ),
      );
    } else if (icon != null) {
      buttonContent = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: spacing.iconSizeMedium, color: iconColor),
          SizedBox(width: spacing.s),
          Text(text),
        ],
      );
    } else {
      buttonContent = Text(text);
    }

    return ElevatedButton(
      style: effectiveStyle,
      onPressed: isLoading ? null : onPressed, // Disable button when loading
      child: buttonContent,
    );
  }
} 