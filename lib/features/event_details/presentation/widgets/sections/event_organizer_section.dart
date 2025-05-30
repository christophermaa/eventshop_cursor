import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class EventOrganizerSection extends StatelessWidget {
  final String? organizationId;
  const EventOrganizerSection({super.key, this.organizationId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // --- SPACING VARIABLES ---
    // Padding for the section header (left, top, bottom)
    final EdgeInsets organizerHeaderPadding = EdgeInsets.only(left: spacing.s, top: spacing.m, bottom: spacing.xs);
    // Margin around the card
    final EdgeInsets organizerCardMargin = EdgeInsets.symmetric(vertical: spacing.xs);
    // Padding inside the card
    final EdgeInsets organizerCardPadding = EdgeInsets.symmetric(vertical: spacing.s, horizontal: spacing.s);
    // Padding between icon and text
    final EdgeInsets iconRightPadding = EdgeInsets.only(right: spacing.s);
    // Spacing between name and description
    final double nameToDescriptionSpacing = spacing.xs;

    // TODO: Replace with real organizer data lookup
    final organizerName = 'Organizer Name';
    final organizerDescription = 'Details about the organizer will appear here.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header outside the card
        Padding(
          padding: organizerHeaderPadding, // Section header spacing
          child: Text(
            'Organizer',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
          ),
        ),
        Card(
          margin: organizerCardMargin, // Card vertical spacing
          child: Padding(
            padding: organizerCardPadding, // Card inner padding
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center, // Vertically center icon
              children: [
                Padding(
                  padding: iconRightPadding, // Icon right padding
                  child: Icon(Icons.account_circle_outlined, color: colorScheme.secondary),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        organizerName,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface, // Black/neutral
                        ),
                      ),
                      SizedBox(height: nameToDescriptionSpacing), // Space between name and description
                      Text(
                        organizerDescription,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
