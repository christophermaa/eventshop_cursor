import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class ItineraryDetails extends StatelessWidget {
  final List<ItineraryItemModel> itineraryItems;
  const ItineraryDetails({super.key, required this.itineraryItems});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final sortedItems = List<ItineraryItemModel>.from(itineraryItems);
    sortedItems.sort((a, b) {
      if (a.dayNumber != null && b.dayNumber != null) {
        final dayComparison = a.dayNumber!.compareTo(b.dayNumber!);
        if (dayComparison != 0) return dayComparison;
      }
      if (a.displayOrder == null && b.displayOrder == null) return 0;
      if (a.displayOrder == null) return 1;
      if (b.displayOrder == null) return -1;
      return a.displayOrder!.compareTo(b.displayOrder!); 
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Itinerary',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: spacing.m),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sortedItems.length,
          itemBuilder: (context, index) {
            final item = sortedItems[index];
            return Card(
              margin: EdgeInsets.only(bottom: spacing.s),
              child: ListTile(
                leading: CircleAvatar(child: Text(item.dayNumber?.toString() ?? (index + 1).toString())),
                title: Text(item.title ?? 'Itinerary Item'),
                subtitle: Text(item.descriptionHtml ?? ''), // TODO: Render HTML if needed
              ),
            );
          },
        ),
      ],
    );
  }
}
