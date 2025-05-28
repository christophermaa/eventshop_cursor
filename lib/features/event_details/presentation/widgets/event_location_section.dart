import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class EventLocationSection extends StatelessWidget {
  final String? locationName;
  const EventLocationSection({super.key, this.locationName});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Location',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: spacing.m),
        Text(
          locationName ?? 'Online Event',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
