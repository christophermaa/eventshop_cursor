import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../../../shared/models/event_detail_models.dart';
import 'itinerary_icon_mapper.dart';

/// Widget for displaying a single itinerary item as a card/tile in the itinerary tab.
///
/// Shows the time, title, location, and uses an icon based on item type.
class ItineraryItemTile extends StatelessWidget {
  final ItineraryItemModel item;
  const ItineraryItemTile({Key? key, required this.item}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String formattedStartTime = item.startTime != null ? DateFormat('HH:mm').format(item.startTime!) : '';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 0),
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: ListTile(
        leading: Icon(ItineraryIconMapper.getIconForItemType(item.itemType), size: 28, color: Theme.of(context).colorScheme.primary),
        title: Row(
          children: [
            if (formattedStartTime.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(formattedStartTime, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ),
            Expanded(
              child: Text(item.title, style: Theme.of(context).textTheme.titleMedium),
            ),
          ],
        ),
        subtitle: (item.locationName?.isNotEmpty ?? false)
            ? Text(item.locationName!, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant))
            : null,
        contentPadding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        minLeadingWidth: 40,
      ),
    );
  }
}
