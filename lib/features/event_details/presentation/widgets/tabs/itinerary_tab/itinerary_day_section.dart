import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/itinerary/itinerary_state.dart';
import 'package:eventshop_cursor/shared/models/itinerary_item_model.dart';
import 'itinerary_time_group.dart';

/// Widget for a single day section in the itinerary tab, including header and time-of-day groups.
///
/// Displays the day number, optional day title, and all grouped time-of-day sections for the day.
class ItineraryDaySection extends StatelessWidget {
  final GroupedItineraryDay day;
  const ItineraryDaySection({Key? key, required this.day}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Text(
            'Day ${day.dayNumber}${day.dayTitle != null ? ': ${day.dayTitle}' : ''}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        ...day.timeGroups.entries.map((entry) =>
        ItineraryTimeGroup(
          timeGroup: GroupedItineraryTimeGroup(label: entry.key, items: entry.value),
        )
      ).toList(),
      ],
    );
  }
}
