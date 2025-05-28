import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';

/// {@template addons_tab}
/// Displays add-ons available for an event (e.g., merchandise, meal packages).
/// Placeholder for future implementation.
/// {@endtemplate}
class AddonsTab extends StatelessWidget {
  /// The detailed event data.
  final FullEventDetailModel eventDetail;

  /// {@macro addons_tab}
  const AddonsTab({super.key, required this.eventDetail});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.l),
        child: const Text('Add-ons information will be displayed here in the future.'),
      ),
    );
  }
}
