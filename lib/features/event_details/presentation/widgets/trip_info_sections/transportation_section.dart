import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/trip_details_model.dart';

/// A section to display transportation details for a trip.
class TransportationSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates a [TransportationSection].
  const TransportationSection({Key? key, required this.tripDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!tripDetails.includesTransport) {
      // Optionally, display a message like: Text('Transportation is not included with this trip.');
      return const SizedBox.shrink(); // Or hide the section entirely
    }

    String detailsText;
    if (tripDetails.transportOverviewShort != null && tripDetails.transportOverviewShort!.isNotEmpty) {
      detailsText = tripDetails.transportOverviewShort!;
    } else {
      detailsText = 'Transportation is included. Specific details will be provided by the organizer or are available in other sections.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Transportation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(detailsText),
        // Consider using HtmlWidget if transportOverviewShort contains complex HTML
      ],
    );
  }
}
