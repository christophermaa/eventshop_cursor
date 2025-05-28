import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

/// A tab to display artist information for a concert event.
class ArtistTab extends StatelessWidget {
  /// The full event detail model.
  final FullEventDetailModel eventDetail;

  /// Creates an [ArtistTab].
  const ArtistTab({Key? key, required this.eventDetail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Implement artist details display
    // Access artists via eventDetail.concertDetails?.artistNames or similar
    final artists = eventDetail.concertDetails?.artistNames ?? [];

    if (artists.isEmpty) {
      return const Center(child: Text('No artist information available.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text('Artists:', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        ...artists.map((name) => Text(name, style: Theme.of(context).textTheme.bodyMedium)),
        // TODO: Add more details like genre, age restriction from concertDetails
      ],
    );
  }
}
