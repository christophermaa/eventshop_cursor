import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';
// Removed: import 'package:eventshop_cursor/features/event_details/presentation/widgets/itinerary_details.dart';

// Import new section widgets
import '../trip_info_sections/key_information_section.dart';
import '../trip_info_sections/meeting_ending_points_section.dart';
import '../trip_info_sections/accommodation_section.dart';
import '../trip_info_sections/transportation_section.dart';
import '../trip_info_sections/organizer_info_section.dart';
import '../trip_info_sections/other_trip_details_section.dart';

/// {@template trip_info_tab}
/// Displays detailed information about a trip, including general details
/// and itinerary items if available.
/// {@endtemplate}
class TripInfoTab extends StatelessWidget {
  /// The detailed event data, expected to have trip details.
  final FullEventDetailModel eventDetail;

  /// {@macro trip_info_tab}
  const TripInfoTab({super.key, required this.eventDetail});

  Widget _buildSectionTitle(BuildContext context, String title, {double topPadding = 0.0}) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    return Padding(
      padding: EdgeInsets.only(top: topPadding, bottom: spacing.s),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailItem(BuildContext context, String label, String? value, {bool isHtml = false}) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold)),
          SizedBox(height: spacing.xxs),
          // TODO: Consider using flutter_html for richer HTML rendering if 'isHtml' is true
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  // Removed _buildBooleanDetailItem as it's no longer used directly in this tab
  // Removed _buildPointDetails as its logic should be within MeetingEndingPointsSection

  Widget _buildListDetailItem(BuildContext context, String label, List<String>? values) {
    if (values == null || values.isEmpty) return const SizedBox.shrink();
    return _buildDetailItem(context, label, values.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    // final textTheme = Theme.of(context).textTheme; // Not directly used now
    final tripDetails = eventDetail.tripDetails;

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
          _buildSectionTitle(context, 'Event Overview'), // Renamed for clarity
          // Access fields from eventDetail for general event info
          _buildDetailItem(context, 'Duration:', 
            eventDetail.startDatetime != null && eventDetail.endDatetime != null 
            ? '${eventDetail.endDatetime!.difference(eventDetail.startDatetime!).inDays} days' 
            : 'N/A'
          ),
          _buildDetailItem(context, 'Description:', eventDetail.descriptionHtml, isHtml: true),
          
          // Trip-specific details from tripDetails
          _buildSectionTitle(context, 'Trip Specifics', topPadding: spacing.m),
          _buildDetailItem(context, 'Tour Type:', tripDetails.tourType.displayName),
          _buildDetailItem(context, 'Activity Level:', tripDetails.activityLevel.displayName),
          _buildDetailItem(context, 'Destination:', '${tripDetails.destinationCity ?? ''}, ${tripDetails.destinationCountryCode ?? ''}'),
          _buildListDetailItem(context, 'Guide Languages:', tripDetails.guideLanguages),
          
          SizedBox(height: spacing.l),
          KeyInformationSection(tripDetails: tripDetails),
          SizedBox(height: spacing.m),
          MeetingEndingPointsSection(tripDetails: tripDetails),
          SizedBox(height: spacing.m),
          AccommodationSection(tripDetails: tripDetails),
          SizedBox(height: spacing.m),
          TransportationSection(tripDetails: tripDetails),
          SizedBox(height: spacing.m),
          OrganizerInfoSection(eventDetail: eventDetail), // Organizer info might use FullEventDetailModel
          SizedBox(height: spacing.m),
          OtherTripDetailsSection(tripDetails: tripDetails),
        ],
      ),
    );
  }
}
