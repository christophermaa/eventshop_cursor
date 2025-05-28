import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/trip_details_model.dart';

/// A section to display other miscellaneous trip details.
class OtherTripDetailsSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates an [OtherTripDetailsSection].
  const OtherTripDetailsSection({Key? key, required this.tripDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
        final List<Widget> detailItems = [];

    // Helper to add detail if value is valid
    void addDetail(String label, String? value) {
      if (value != null && value.isNotEmpty) {
        detailItems.add(_buildDetailItem(label, value));
      }
    }

    // Destination
    String destination = '';
    if (tripDetails.destinationCity != null && tripDetails.destinationCity!.isNotEmpty) {
      destination += tripDetails.destinationCity!;
    }
    if (tripDetails.destinationCountryCode != null && tripDetails.destinationCountryCode!.isNotEmpty) {
      if (destination.isNotEmpty) destination += ', ';
      destination += tripDetails.destinationCountryCode!;
    }
    addDetail('Destination:', destination);

    // Tour Type
    addDetail('Tour Type:', tripDetails.tourType.displayName);

    // Activity Level
    addDetail('Activity Level:', tripDetails.activityLevel.displayName);

    // Min Age Requirement
    if (tripDetails.minAgeRequirement != null) {
      addDetail('Minimum Age:', '${tripDetails.minAgeRequirement} years');
    }

    // Group Size
    String groupSize = '';
    if (tripDetails.minGroupSize != null) {
      groupSize += 'Min: ${tripDetails.minGroupSize}';
    }
    if (tripDetails.maxGroupSize != null) {
      if (groupSize.isNotEmpty) groupSize += ', ';
      groupSize += 'Max: ${tripDetails.maxGroupSize}';
    }
    addDetail('Group Size:', groupSize);

    // Private Booking
    addDetail('Private Booking Possible:', tripDetails.privateBookingPossible ? 'Yes' : 'No');

    // Guide Languages
    if (tripDetails.guideLanguages != null && tripDetails.guideLanguages!.isNotEmpty) {
      addDetail('Guide Languages:', tripDetails.guideLanguages!.join(', '));
    }

    // Key Destinations Summary
    if (tripDetails.keyDestinationsSummary != null && tripDetails.keyDestinationsSummary!.isNotEmpty) {
      addDetail('Key Destinations:', tripDetails.keyDestinationsSummary!.join(', '));
    }

    if (detailItems.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Other Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...detailItems,
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
