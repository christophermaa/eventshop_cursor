import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
// Consider intl package for date formatting: import 'package:intl/intl.dart';

class EventDateTimeSection extends StatelessWidget {
  final DateTime? startDatetime;
  final DateTime? endDatetime;
  const EventDateTimeSection({super.key, this.startDatetime, this.endDatetime});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    String dateText;
    if (startDatetime != null && endDatetime != null) {
      // TODO: Use DateFormat for better formatting and localization
      // Example: DateFormat.yMMMd().format(startDatetime!.toLocal())
      dateText = '${startDatetime!.toLocal().toString().split(' ')[0]} - ${endDatetime!.toLocal().toString().split(' ')[0]}';
    } else if (startDatetime != null) {
      dateText = 'Starts: ${startDatetime!.toLocal().toString().split(' ')[0]}';
    } else {
      dateText = 'Dates not available';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dates & Times',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: spacing.m),
        Text(
          dateText,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
