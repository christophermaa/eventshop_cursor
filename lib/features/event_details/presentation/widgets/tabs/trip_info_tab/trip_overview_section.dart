
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart'; // Assuming flutter_html is available
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';

/// Displays an overview of the trip, including summary, description, and key details as chips.
class TripOverviewSection extends StatelessWidget {
  final EventModel event;
  final TripDetailsModel? tripDetails;

  const TripOverviewSection({
    super.key,
    required this.event,
    this.tripDetails,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    String durationText = 'N/A';
    // event.startDatetime and event.endDatetime are non-nullable.
    final duration = event.endDatetime.difference(event.startDatetime);
    if (duration.inDays > 0) {
      durationText = '${duration.inDays} day${duration.inDays > 1 ? 's' : ''}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Bold summary as subtitle
        if (event.shortSummary != null && event.shortSummary!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: spacing.m, bottom: spacing.s),
            child: Text(
              event.shortSummary!,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        // 2. Duration line (e.g., '4 days, 10.12.25–15.12.25')
        Padding(
          padding: EdgeInsets.only(bottom: spacing.m),
          child: Text(
            durationText.isNotEmpty
              ? 
                '${event.startDatetime.day.toString().padLeft(2, '0')}.${event.startDatetime.month.toString().padLeft(2, '0')}.${event.startDatetime.year.toString().substring(2)}–'
                '${event.endDatetime.day.toString().padLeft(2, '0')}.${event.endDatetime.month.toString().padLeft(2, '0')}.${event.endDatetime.year.toString().substring(2)}'
              : '',
            style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
        ),
        // 3. Info chips (date, tour type, activity)
        Padding(
          padding: EdgeInsets.symmetric(vertical: spacing.s),
          child: Wrap(
            spacing: spacing.s,
            runSpacing: spacing.s,
            children: [
              _buildInfoChip(
                context,
                icon: Icons.calendar_today_outlined,
                label: durationText.isNotEmpty
                  ? durationText
                  : '',
              ),
              if (tripDetails?.tourType != null)
                _buildInfoChip(context, icon: Icons.map_outlined, label: tripDetails!.tourType!.displayName),
              if (tripDetails?.activityLevel != null)
                _buildInfoChip(context, icon: Icons.fitness_center, label: tripDetails!.activityLevel!.displayName),
            ],
          ),
        ),
        // 4. Description
        if (event.descriptionHtml != null && event.descriptionHtml!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.xs),
            child: Html(
              data: event.descriptionHtml!,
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
          ),
        const Divider(),
      ],
    );
  }

  Widget _buildInfoChip(BuildContext context, {IconData? icon, required String label}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final spacing = theme.extension<AppSpacing>()!;

    return Chip(
      avatar: icon != null ? Icon(icon, size: 18, color: colorScheme.onPrimaryContainer) : null,
      label: Text(label),
      backgroundColor: colorScheme.primaryContainer,
      labelStyle: textTheme.labelLarge?.copyWith(color: colorScheme.onPrimaryContainer),
      padding: EdgeInsets.symmetric(horizontal: spacing.s, vertical: spacing.xs),
    );
  }
}
