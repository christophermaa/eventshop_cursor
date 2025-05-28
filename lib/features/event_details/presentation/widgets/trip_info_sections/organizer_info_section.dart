import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart'; // For FullEventDetailModel if needed for organizer
// Or import 'package:eventshop_cursor/features/event_details/data/models/trip_details_model.dart'; if organizer info is there

// You might want to reuse/adapt `event_organizer_section.dart` if it's suitable
// For now, a placeholder:

/// A section to display organizer information for a trip.
class OrganizerInfoSection extends StatelessWidget {
  /// The full event detail model (might contain organizer info not specific to trip_details).
  final FullEventDetailModel eventDetail;

  /// Creates an [OrganizerInfoSection].
  const OrganizerInfoSection({Key? key, required this.eventDetail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
        final organizationId = eventDetail.organizationId;

    if (organizationId == null || organizationId.isEmpty) {
      return const SizedBox.shrink(); // No organization ID to fetch details
    }

    // TODO: Fetch and display full organizer details using organizationId.
    // For now, displaying a placeholder or the ID itself.

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Organizer Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('Organizer ID: $organizationId', style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 8),
        const Text(
          'Full organizer details (name, logo, bio, contact) will be loaded here.',
          style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
        ),
        // Placeholder for future buttons or detailed info
        // Example:
        // ElevatedButton(onPressed: () {}, child: Text('View Organizer Profile')),
        // ElevatedButton(onPressed: () {}, child: Text('Contact Organizer')),
      ],
    );
  }
}
