import 'package:flutter/material.dart';
import 'package:eventshop_cursor/shared/models/itinerary_item_model.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/itinerary/itinerary_state.dart';
import 'itinerary_item_tile.dart';
import 'package:eventshop_cursor/shared/models/enum/itinerary_item_type_enum.dart';

/// Widget for a time-of-day group (e.g., Morning, Afternoon) within a day in the itinerary tab.
///
/// Filters and displays all items belonging to this time group.
class ItineraryTimeGroup extends StatelessWidget {
  final GroupedItineraryTimeGroup timeGroup;
  const ItineraryTimeGroup({Key? key, required this.timeGroup}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = timeGroup.items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Text(
            timeGroup.label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        ...items.where(_shouldShowItem).map((item) => ItineraryItemTile(item: item)).toList(),
      ],
    );
  }

  // Only show major transfers or non-transfer items
  bool _shouldShowItem(ItineraryItemModel item) {
    if (item.itemType == ItineraryItemTypeEnum.transfer) {
      final lowerTitle = item.title.toLowerCase();
      if (lowerTitle.contains('airport') || lowerTitle.contains('train') || lowerTitle.contains('boat')) return true;
      final transfers = timeGroup.items.where((i) => i.itemType == ItineraryItemTypeEnum.transfer).toList();
      if (transfers.isNotEmpty && (item == transfers.first || item == transfers.last)) return true;
      return false;
    }
    return true;
  }
}
