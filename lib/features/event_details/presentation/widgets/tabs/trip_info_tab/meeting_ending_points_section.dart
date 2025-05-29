import 'package:eventshop_cursor/shared/models/meeting_point_details_model.dart';
import 'package:flutter/material.dart';
import '../../../../../../../shared/models/trip_details_model.dart';

/// A section to display meeting and ending points for a trip.
class MeetingEndingPointsSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates a [MeetingEndingPointsSection].
  const MeetingEndingPointsSection({Key? key, required this.tripDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final meetingPoint = tripDetails.meetingPointDetails;
    final endingPoint = tripDetails.endingPointDetails;

    if (meetingPoint == null && endingPoint == null) {
      return const SizedBox.shrink(); // Or a 'No details' message
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Meeting & Ending Points', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (meetingPoint != null)
          _PointDisplay(
            title: 'Meeting Point',
            pointDetails: meetingPoint,
          ),
        if (meetingPoint != null && endingPoint != null)
          const SizedBox(height: 24),
        if (endingPoint != null)
          _PointDisplay(
            title: 'Ending Point',
            pointDetails: endingPoint,
          ),
      ],
    );
  }
}

class _PointDisplay extends StatelessWidget {
  final String title;
  final MeetingPointDetailsModel pointDetails;

  const _PointDisplay({required this.title, required this.pointDetails});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        if (pointDetails.time != null && pointDetails.time!.isNotEmpty)
          _buildDetailItem('Time:', pointDetails.time!),
        if (pointDetails.address != null && pointDetails.address!.isNotEmpty)
          _buildDetailItem('Address:', pointDetails.address!),
        if (pointDetails.description != null && pointDetails.description!.isNotEmpty)
          _buildDetailItem('Description:', pointDetails.description!),
        if (pointDetails.instructionsHtml != null && pointDetails.instructionsHtml!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Instructions:', style: TextStyle(fontWeight: FontWeight.w500)),
                Text(pointDetails.instructionsHtml!), // Consider HtmlWidget
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
