import 'package:flutter/material.dart';
import 'package:eventshop_cursor/shared/widgets/loading/event_card_shimmer.dart'; // Path to shared EventCardShimmer
import 'package:eventshop_cursor/core/theme/app_theme.dart';

/// {@template event_list_shimmer}
/// Displays a list of [EventCardShimmer] widgets.
///
/// Useful for showing a loading state for a list or grid of events.
/// Can be used across different features.
/// {@endtemplate}
class EventListShimmer extends StatelessWidget {
  /// The number of shimmer cards to display.
  final int itemCount;

  /// Determines if the shimmer items should be laid out as a grid.
  final bool isGridView;

  /// {@macro event_list_shimmer}
  const EventListShimmer({
    super.key,
    this.itemCount = 5, 
    this.isGridView = false,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    // These values might need adjustment based on the shared EventCardShimmer's actual rendering
    const double estimatedCardHeight = 340; // This was for the old local shimmer
    const double cardWidthForGrid = 300; // This was for the old local shimmer

    // For the shared EventCardShimmer, cardWidth and cardHeight are optional.
    // If not passed, the shimmer tries to adapt. For a grid, we might want to suggest a width.

    if (isGridView) {
      final screenWidth = MediaQuery.of(context).size.width;
      // Consider available width after edge padding
      final availableWidthForGrid = screenWidth - (spacing.edge * 2);
      // Calculate crossAxisCount based on a target card width for grid view
      final crossAxisCount = (availableWidthForGrid / (cardWidthForGrid + spacing.s)).floor().clamp(1, 4); 

      return GridView.builder(
        padding: EdgeInsets.all(spacing.edge), 
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          // The childAspectRatio should ideally match the aspect ratio EventCardShimmer will take
          // when cardWidth/cardHeight are not specified, or be calculated if we provide them.
          // This might need tweaking after observing the shared shimmer's behavior.
          childAspectRatio: cardWidthForGrid / estimatedCardHeight, // Example: Adjust if needed
          crossAxisSpacing: spacing.s, 
          mainAxisSpacing: spacing.s, 
        ),
        // For the shared EventCardShimmer, we pass isInCarousel: false.
        // cardWidth could be passed here if a specific grid item width is desired.
        itemBuilder: (context, index) => const EventCardShimmer(isInCarousel: false, cardWidth: cardWidthForGrid), // Pass isInCarousel and optional cardWidth
        physics: const NeverScrollableScrollPhysics(), 
      );
    } else {
      // ListView uses EventCardShimmer without explicit width/height, letting it adapt.
      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: spacing.edge, vertical: spacing.s), // Added horizontal padding for consistency
        itemCount: itemCount,
        itemBuilder: (context, index) => Padding(
          padding: EdgeInsets.only(bottom: spacing.s), // Add some spacing between list items
          child: const EventCardShimmer(isInCarousel: false), // Pass isInCarousel
        ),
        physics: const NeverScrollableScrollPhysics(), 
      );
    }
  }
} 