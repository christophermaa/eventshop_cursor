import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Added for AppSpacing and theme
import 'package:flutter_html/flutter_html.dart'; // Added for HTML content
import '../../../../../../../shared/models/trip_details_model.dart';

/// A section to display key information for a trip, typically provided by the organizer.
class KeyInformationSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates a [KeyInformationSection].
  const KeyInformationSection({Key? key, required this.tripDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    final sections = tripDetails.keyInformationSections;

    if (sections == null || sections.isEmpty) {
      return const SizedBox.shrink();
    }

    // --- SPACING VARIABLES ---
    // Padding for the section header (left, top, bottom)
    final EdgeInsets infoHeaderPadding = EdgeInsets.only(left: spacing.s, top: spacing.xs, bottom: spacing.xs);
    // Margin around the info card
    final EdgeInsets infoCardMargin = EdgeInsets.only(top: spacing.m);
    // Padding inside the card
    final EdgeInsets infoCardPadding = EdgeInsets.fromLTRB(spacing.s, spacing.m, spacing.s,0);
    // Spacing between each info item (row)
    final double infoItemSpacing = spacing.xs;
    // Padding between icon and text
    final EdgeInsets iconRightPadding = EdgeInsets.only(right: spacing.s);
    // Spacing between section title and HTML content
    final double titleToHtmlSpacing = 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: infoHeaderPadding, // Section header spacing
          child: Text(
            'Information',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
          ),
        ),
        Card(
          margin: infoCardMargin, // Card vertical spacing
          child: Padding(
            padding: infoCardPadding, // Card inner padding
            child: Column(
              children: sections.map((section) {
                return Padding(
                  padding: EdgeInsets.only(bottom: infoItemSpacing), // Spacing between items
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (section.iconIdentifier != null && section.iconIdentifier!.isNotEmpty)
                        Padding(
                          padding: iconRightPadding, // Icon right padding
                          child: Icon(_getIconData(section.iconIdentifier!), color: colorScheme.secondary, size: 20),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (section.title != null && section.title!.isNotEmpty)
                              Text(
                                section.title!,
                                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            if (section.title != null && section.title!.isNotEmpty && section.contentHtml != null && section.contentHtml!.isNotEmpty)
                              SizedBox(height: titleToHtmlSpacing), // Spacing between title and HTML
                            if (section.contentHtml != null && section.contentHtml!.isNotEmpty)
                              Html(
                                data: section.contentHtml!,
                                style: {
                                  "body": Style(
                                    fontSize: FontSize(textTheme.bodyMedium!.fontSize!),
                                    color: textTheme.bodyMedium!.color,
                                    margin: Margins.zero,
                                    padding: HtmlPaddings.zero,
                                    textAlign: TextAlign.left,
                                  ),
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // Helper to map icon string identifiers to IconData
  // This is a basic example; you might need a more robust solution
  IconData _getIconData(String identifier) {
    switch (identifier.toLowerCase()) {
      case 'info':
      case 'information':
        return Icons.info_outline;
      case 'alert':
        return Icons.warning_amber_outlined;
      case 'safety':
        return Icons.health_and_safety_outlined;
      case 'food':
      case 'restaurant':
        return Icons.restaurant_outlined;
      case 'bring':
      case 'packing':
        return Icons.luggage_outlined;
      case 'document':
      case 'passport':
        return Icons.description_outlined;
      // Add more cases as needed
      default:
        return Icons.label_important_outline; // Default icon
    }
  }
}
