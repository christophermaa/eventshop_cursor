import 'package:flutter/material.dart';
import './event_card_shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Import AppSpacing

/// {@template event_list_shimmer}
/// Displays a list of [EventCardShimmer] widgets.
///
/// Useful for showing a loading state for a list or grid of events.
/// {@endtemplate}
class EventListShimmer extends StatelessWidget {
  /// The number of shimmer cards to display.
  final int itemCount;

  /// Determines if the shimmer items should be laid out as a grid.
  final bool isGridView;

  /// {@macro event_list_shimmer}
  const EventListShimmer({
    super.key,
    this.itemCount = 5, // Default to 5 shimmer items
    this.isGridView = false,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    // Estimate card height for GridView aspect ratio. 
    // This is a rough estimate: Image (200) + Padding (16*2) + Title (24) + Text lines (16*2) + summary (14*2) + Price (20) ~ 330-350
    // This should ideally be calculated more precisely or EventCardShimmer given a fixed height if aspect ratio is critical.
    const double estimatedCardHeight = 340;
    const double cardWidth = 300; // Approximate width of an EventCardWidget

    if (isGridView) {
      final screenWidth = MediaQuery.of(context).size.width;
      // Adjust crossAxisCount calculation to use AppSpacing for edge padding if any
      final availableWidth = screenWidth - (spacing.edge * 2); // Assuming edge padding on both sides of the grid
      final crossAxisCount = (availableWidth / (cardWidth + spacing.s)).floor().clamp(1, 4); 

      return GridView.builder(
        padding: EdgeInsets.all(spacing.edge), // Use AppSpacing
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: cardWidth / estimatedCardHeight, 
          crossAxisSpacing: spacing.s, // Use AppSpacing
          mainAxisSpacing: spacing.s, // Use AppSpacing
        ),
        itemBuilder: (context, index) => const EventCardShimmer(),
        physics: const NeverScrollableScrollPhysics(), 
      );
    } else {
      return ListView.builder(
        padding: EdgeInsets.symmetric(vertical: spacing.s), // Padding for top/bottom of list
        itemCount: itemCount,
        itemBuilder: (context, index) => const EventCardShimmer(),
        physics: const NeverScrollableScrollPhysics(), 
      );
    }
  }
} 