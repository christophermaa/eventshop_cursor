import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/trip_details_model.dart';

/// A section to display accommodation details for a trip.
class AccommodationSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates an [AccommodationSection].
  const AccommodationSection({Key? key, required this.tripDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!tripDetails.includesAccommodation) {
      // Optionally, display a message like: Text('Accommodation is not included with this trip.');
      return const SizedBox.shrink(); // Or hide the section entirely
    }

    String detailsText;
    if (tripDetails.accommodationOverviewShort != null && tripDetails.accommodationOverviewShort!.isNotEmpty) {
      detailsText = tripDetails.accommodationOverviewShort!;
    } else {
      detailsText = 'Accommodation is included. Specific details will be provided by the organizer or are available in other sections.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Accommodation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(detailsText),
        // Consider using HtmlWidget if accommodationOverviewShort contains complex HTML
      ],
    );
  }
}
