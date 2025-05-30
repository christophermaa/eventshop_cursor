import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart'; // Assuming flutter_html is available
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';

/// A section to display trip highlights (itinerary summary).
class HighlightsSection extends StatelessWidget {
  final TripDetailsModel tripDetails;

  const HighlightsSection({super.key, required this.tripDetails});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    final summaryHtml = tripDetails.itinerarySummaryHtml;

    if (summaryHtml == null || summaryHtml.isEmpty) {
      return const SizedBox.shrink();
    }

    // Spacing and padding for this section
    // Controls the left, top, and bottom padding for the Highlights header
    final EdgeInsets highlightsHeaderPadding = EdgeInsets.only(left: spacing.s, top: spacing.s, bottom: spacing.s);
    // Controls the vertical margin around the highlights card
    final EdgeInsets highlightsCardMargin = EdgeInsets.symmetric(vertical: spacing.xxs);
    // Controls the ListTile content padding inside the card
    final EdgeInsets highlightsTileContentPadding = EdgeInsets.only(top: spacing.xxs, left: spacing.s);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: highlightsHeaderPadding, // Section header spacing
          child: Text(
            'Highlights',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
          ),
        ),
        Card(
          margin: highlightsCardMargin, // Card vertical spacing
          child: ListTile(
            leading: Icon(Icons.star_outline, color: colorScheme.secondary),
            contentPadding: highlightsTileContentPadding, // Explicit content padding
            subtitle: Html(
              data: summaryHtml,
              style: {
                "body": Style(
                  fontSize: FontSize(textTheme.bodyMedium!.fontSize!),
                  color: textTheme.bodyMedium!.color,
                  margin: Margins.zero,
                  textAlign: TextAlign.left,
                ),
              },
            ),
          ),
        ),
      ],
    );
  }
}
