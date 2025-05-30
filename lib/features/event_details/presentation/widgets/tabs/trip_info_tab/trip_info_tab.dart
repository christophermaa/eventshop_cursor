import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import '../../../../../../../shared/models/event_model.dart';
import '../../../../../../../shared/models/trip_details_model.dart';
// Removed: import 'package:eventshop_cursor/features/event_details/presentation/widgets/itinerary_details.dart';

// Import new section widgets
import 'key_information_section.dart';
import 'accommodation_section.dart';
import 'transportation_section.dart';
import 'other_trip_details_section.dart';
import 'trip_overview_section.dart'; // Import the new section
import 'key_destinations_list_section.dart'; // Import KeyDestinationsListSection
import 'highlights_section.dart'; // Import HighlightsSection
import 'package:eventshop_cursor/features/event_details/presentation/widgets/sections/event_organizer_section.dart';

/// {@template trip_info_tab}
/// Displays detailed information about a trip, including general details
/// and itinerary items if available.
/// {@endtemplate}
/// {@template trip_info_tab}
/// Displays detailed information about a trip, including general event info and trip-specific sections.
/// Accepts [EventModel] and [TripDetailsModel] (if available).
/// {@endtemplate}
class TripInfoTab extends StatelessWidget {
  /// The general event data (always present).
  final EventModel event;
  /// The trip-specific details (may be null for non-trip events).
  final TripDetailsModel? tripDetails;

  /// {@macro trip_info_tab}
  const TripInfoTab({super.key, required this.event, this.tripDetails});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    // final textTheme = Theme.of(context).textTheme; // Not directly used now
    if (tripDetails == null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(spacing.l),
          child: const Text('No trip details available for this event.'),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 'Event Overview' title removed (handled by AppBar or page title)
          // 'Duration' detail item removed (now part of TripOverviewSection)
          // 'Description' detail item removed (now part of TripOverviewSection)

          TripOverviewSection(event: event, tripDetails: tripDetails),
          SizedBox(height: spacing.m), // Add spacing after the new section

          if (tripDetails != null) ...[
            // _buildSectionTitle(context, 'Trip Specifics', topPadding: spacing.m), // Removed, content moved to TripOverviewSection
            // _buildDetailItem(context, 'Tour Type:', tripDetails?.tourType?.displayName), // Moved
            // _buildDetailItem(context, 'Activity Level:', tripDetails?.activityLevel?.displayName), // Moved
            // _buildDetailItem(context, 'Destination:', '${tripDetails?.destinationCity ?? ''}, ${tripDetails?.destinationCountryCode ?? ''}'), // Moved
            // _buildListDetailItem(context, 'Guide Languages:', tripDetails?.guideLanguages), // Moved

            // SizedBox(height: spacing.l), // Adjust spacing as needed
            HighlightsSection(tripDetails: tripDetails!),
            SizedBox(height: spacing.m),
            KeyDestinationsListSection(tripDetails: tripDetails!),
            SizedBox(height: spacing.m),
            AccommodationSection(tripDetails: tripDetails!),
            SizedBox(height: spacing.m),
            TransportationSection(tripDetails: tripDetails!),
            SizedBox(height: spacing.m),
            KeyInformationSection(tripDetails: tripDetails!),
            SizedBox(height: spacing.m),
            OtherTripDetailsSection(tripDetails: tripDetails!),
            SizedBox(height: spacing.m),
          ],
          EventOrganizerSection(organizationId: event.organizationId),
          SizedBox(height: spacing.xl * 2), // Extra space so Book Now button does not cover organizer

        ],
      ),
    );
  }
}
