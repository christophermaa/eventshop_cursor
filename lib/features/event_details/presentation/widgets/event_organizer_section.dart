import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class EventOrganizerSection extends StatelessWidget {
  final String? organizationId;
  const EventOrganizerSection({super.key, this.organizationId});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    // TODO: Fetch and display actual organizer details using organizationId
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Organizer',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: spacing.m),
        Text(
          organizationId != null ? 'Organizer ID: $organizationId' : 'Organizer information not available',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        // Example: You might add a button to view organizer profile
        // TextButton(onPressed: () {}, child: Text('View Organizer Profile')),
      ],
    );
  }
}
