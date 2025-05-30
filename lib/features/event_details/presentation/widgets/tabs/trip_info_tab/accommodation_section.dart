import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import '../../../../../../../shared/models/trip_details_model.dart';

/// A section to display accommodation details for a trip in a list-tile style.
class AccommodationSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates an [AccommodationSection].
  const AccommodationSection({super.key, required this.tripDetails});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    if (!tripDetails.includesAccommodation) {
      // You could return a ListTile saying 'Not Included' or simply hide.
      // For now, hiding if not included, as per original logic.
      return const SizedBox.shrink();
    }

    String overview = tripDetails.accommodationOverviewShort ?? 
                      'Details about accommodation will be provided.';
    if (tripDetails.accommodationOverviewShort != null && tripDetails.accommodationOverviewShort!.isEmpty) {
        overview = 'Details about accommodation will be provided.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spacing.s, top: spacing.m, bottom: spacing.xs),
          child: Text(
            'Accommodation',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
          ),
        ),
        Card(
          margin: EdgeInsets.symmetric(vertical: spacing.xs),
          child: ListTile(
            leading: Icon(Icons.hotel_outlined, color: colorScheme.secondary),
            subtitle: Text(overview, style: textTheme.bodyMedium),
            contentPadding: EdgeInsets.all(spacing.s),
          ),
        ),
      ],
    );
  }
}
