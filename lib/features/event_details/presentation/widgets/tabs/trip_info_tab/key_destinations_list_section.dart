// Currently unused; destinations are shown as chips in the overview section.
import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';

/// A section to display key destinations as a list.
class KeyDestinationsListSection extends StatelessWidget {
  final TripDetailsModel tripDetails;

  const KeyDestinationsListSection({super.key, required this.tripDetails});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    final destinations = tripDetails.keyDestinationsSummary;

    if (destinations == null || destinations.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spacing.s, top: spacing.s, bottom: spacing.xs),
          child: Text(
            'Destinations',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
          ),
        ),
        Card(
          margin: EdgeInsets.symmetric(vertical: spacing.xs),
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: destinations.length,
            itemBuilder: (context, index) {
              return ListTile(
                leading: Icon(Icons.place_outlined, color: colorScheme.secondary),
                title: Text(destinations[index], style: textTheme.bodyMedium),
                contentPadding: EdgeInsets.symmetric(horizontal: spacing.s),
              );
            },
          ),
        ),
      ],
    );
  }
}
