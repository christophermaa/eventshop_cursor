import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

/// A tab to display the detailed, day-by-day example itinerary for a trip event.
class ItineraryTab extends StatelessWidget {
  /// The full event detail model.
  final FullEventDetailModel eventDetail;

  /// Creates an [ItineraryTab].
  const ItineraryTab({Key? key, required this.eventDetail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final itineraryItems = eventDetail.itineraryItems;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Example Itinerary', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8.0),
          Text(
            '(Please note: This is a sample itinerary and may be subject to change. Refer to communications from the organizer for the most up-to-date information.)',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 16.0),
          if (itineraryItems == null || itineraryItems.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 30.0),
                child: Column(
                  children: [
                    Icon(Icons.map_outlined, size: 48, color: Theme.of(context).disabledColor),
                    const SizedBox(height: 12),
                    const Text('No detailed itinerary available for this event yet.'),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: itineraryItems.length,
              separatorBuilder: (context, index) => const Divider(height: 24),
              itemBuilder: (context, index) {
                final item = itineraryItems[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (item.dayNumber != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Day ${item.dayNumber}',
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item.title ?? 'Unnamed Itinerary Item',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10.0),
                      if (item.startTime != null)
                        _buildInfoRow(
                          context,
                          icon: Icons.access_time_rounded,
                          text: 'Time: ${DateFormat.jm(Localizations.localeOf(context).toString()).format(item.startTime!.toLocal())}${item.endTime != null ? ' - ${DateFormat.jm(Localizations.localeOf(context).toString()).format(item.endTime!.toLocal())}' : ''}',
                        ),
                      if (item.durationMinutes != null)
                         _buildInfoRow(
                          context,
                          icon: Icons.timer_outlined,
                          text: 'Duration: ${item.durationMinutes} minutes',
                         ),
                      if (item.locationName != null && item.locationName!.isNotEmpty) ...[
                        const SizedBox(height: 4.0),
                        _buildInfoRow(
                          context,
                          icon: Icons.location_on_outlined,
                          text: 'Location: ${item.locationName}',
                        ),
                      ],
                      if (item.descriptionHtml != null && item.descriptionHtml!.isNotEmpty) ...[
                        const SizedBox(height: 10.0),
                        // Consider using flutter_html package for rich text
                        Padding(
                          padding: const EdgeInsets.only(left: 4.0), // Align with icon rows if desired
                          child: Text(
                            item.descriptionHtml!, // Basic text rendering
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                       if (item.isOptional == true) ...[
                        const SizedBox(height: 10.0),
                        Chip(
                          avatar: Icon(Icons.info_outline, size: 18, color: Theme.of(context).colorScheme.onSecondaryContainer),
                          label: const Text('Optional Activity'),
                          backgroundColor: Theme.of(context).colorScheme.secondaryContainer.withOpacity(0.7),
                          labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer),
                          visualDensity: VisualDensity.compact,
                        ),
                      ]
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, {required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8.0),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
