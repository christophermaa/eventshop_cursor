import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/event_products_section.dart';

/// {@template tickets_tab}
/// Displays the tickets/products available for an event.
/// {@endtemplate}
class TicketsTab extends StatelessWidget {
  /// The detailed event data.
  final FullEventDetailModel eventDetail;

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
          EventProductsSection(products: eventDetail.products ?? []),
          // Add more ticket-specific UI elements here if needed in the future
        ],
      ),
    );
  }
}
