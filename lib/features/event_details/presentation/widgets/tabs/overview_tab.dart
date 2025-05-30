import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/shared/models/event_model.dart';
// import '../../../../../../../shared/models/event_detail_models.dart'; // Potentially remove if EventModel covers all needs here
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_description_section.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_datetime_section.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_location_section.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_organizer_section.dart';

/// {@template overview_tab}
/// Displays the overview content for an event, including description, date/time, location, and organizer.
/// {@endtemplate}
class OverviewTab extends StatelessWidget {
  /// The detailed event data.
  final EventModel eventDetail;

  /// {@macro overview_tab}
  const OverviewTab({super.key, required this.eventDetail});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;

    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.l), // Use consistent padding
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EventDescriptionSection(descriptionHtml: eventDetail.descriptionHtml),
          SizedBox(height: spacing.l),
          EventDateTimeSection(
            startDatetime: eventDetail.startDatetime,
            endDatetime: eventDetail.endDatetime,
          ),
          SizedBox(height: spacing.l),
          EventLocationSection(locationName: eventDetail.locationName),
          SizedBox(height: spacing.l),
          EventOrganizerSection(organizationId: eventDetail.organizationId),
        ],
      ),
    );
  }
}
