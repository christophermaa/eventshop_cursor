import 'package:flutter/material.dart';
import 'package:eventshop_cursor/shared/localization/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart'; // Adjust the import based on your project structure

/// A dedicated widget for a search input field, styled for consistency.
class SearchBarWidget extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hintText;
  final Color? fillColor;
  final Color? iconColor;
  final Color? textColor;

  const SearchBarWidget({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hintText = '',
    this.fillColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!; // Accessing AppSpacing for consistent spacing
    final l10n = AppLocalizations.of(context);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: TextStyle(color: textColor ?? theme.colorScheme.onSurface),
      decoration: InputDecoration(
        hintText: hintText.isNotEmpty ? hintText : l10n.searchBarHint,
        hintStyle: TextStyle(color: (textColor ?? theme.colorScheme.onSurface).withOpacity(0.6)),
        prefixIcon: Icon(Icons.search, color: iconColor ?? theme.colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50), // Use AppSpacing for border radius
          borderSide: BorderSide.none, // No visible border by default
        ),
        filled: false,
        fillColor: fillColor ?? theme.colorScheme.surfaceContainerHighest.withOpacity(0.7),
        contentPadding: EdgeInsets.symmetric(vertical: spacing.m, horizontal: spacing.l), // Use AppSpacing for padding
      ),
    );
  }
} 