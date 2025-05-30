import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/shared/models/event_model.dart';


/// {@template tickets_tab}
/// Displays the tickets/products available for an event.
/// {@endtemplate}
class TicketsTab extends StatelessWidget {
  /// The detailed event data.
  final EventModel eventDetail;

  /// {@macro tickets_tab}
  const TicketsTab({super.key, required this.eventDetail});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;

    return SingleChildScrollView(
      padding: EdgeInsets.all(spacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          // Add more ticket-specific UI elements here if needed in the future
        ],
      ),
    );
  }
}
