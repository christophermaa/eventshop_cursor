import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Import AppSpacing

/// {@template event_card_shimmer}
/// A widget that displays a shimmer loading effect, mimicking the layout of [EventCardWidget].
///
/// Used to provide a smooth loading experience while event data is being fetched.
/// {@endtemplate}
class EventCardShimmer extends StatelessWidget {
  /// Flag to indicate if the shimmer is for a card within a carousel.
  /// This will affect padding and potentially hide elements like chips.
  final bool isInCarousel;

  /// The explicit width for the shimmer card, typically passed from [EventCarouselWidget].
  final double? cardWidth;

  /// The explicit height for the shimmer card, typically passed from [EventCarouselWidget].
  final double? cardHeight;
  
  /// {@macro event_card_shimmer}
  const EventCardShimmer({super.key, this.isInCarousel = false, this.cardWidth, this.cardHeight});

  Widget _buildShimmerLine({
    required BuildContext context, 
    required double height, 
    required double width, 
    required AppSpacing spacing
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest, // Use a theme color for shimmer elements
        borderRadius: BorderRadius.circular(spacing.borderRadiusSmall), // Use AppSpacing
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    // Using M3 surface container colors for shimmer effect if possible
    final shimmerBaseColor = colorScheme.surfaceContainerHighest; 
    final shimmerHighlightColor = colorScheme.surfaceContainer; 

    final double contentPadding = isInCarousel ? spacing.s : spacing.cardPadding;
    final double titleBottomSpacing = isInCarousel ? spacing.xs : spacing.s;
    
    // Use a fixed aspect ratio for the image placeholder, consistent with EventCardWidget
    const double imageAspectRatio = 16/9;
    // Calculate image height based on cardWidth if available, otherwise use a default
    final double imageHeight = cardWidth != null 
        ? cardWidth! / imageAspectRatio 
        : (isInCarousel ? 100 : 150); // Fallback image height

    final double titleHeight = isInCarousel ? 16 : 20;
    final double textLineHeight = isInCarousel ? 12 : 14;
    final double priceHeight = isInCarousel ? 14 : 18;
    final double priceWidth = isInCarousel ? 40 : 60;

    return Shimmer.fromColors(
      baseColor: shimmerBaseColor,
      highlightColor: shimmerHighlightColor,
      child: SizedBox(
        width: cardWidth, // Apply explicit width if provided
        height: cardHeight, // Apply explicit height if provided
        child: Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // Ensure column takes minimum necessary space
            children: [
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(spacing.borderRadiusLarge), 
                  topRight: Radius.circular(spacing.borderRadiusLarge),
                ),
                child: Container(
                  height: imageHeight, 
                  width: cardWidth ?? double.infinity, // Take full width of card for image placeholder
                  color: colorScheme.surfaceContainerHighest, 
                ),
              ),
              Padding(
                  padding: EdgeInsets.all(contentPadding), 
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildShimmerLine(context: context, height: titleHeight, width: double.infinity, spacing: spacing), 
                          SizedBox(height: titleBottomSpacing), 
                          _buildShimmerLine(context: context, height: textLineHeight, width: double.infinity * 0.7, spacing: spacing), 
                          SizedBox(height: spacing.xs), 
                          _buildShimmerLine(context: context, height: textLineHeight, width: double.infinity * (isInCarousel ? 0.9 : 0.5), spacing: spacing), 
                          
                          if (!isInCarousel) ...[
                            SizedBox(height: spacing.s),
                            _buildShimmerLine(context: context, height: textLineHeight, width: double.infinity * 0.9, spacing: spacing), 
                            SizedBox(height: spacing.xs),
                            _buildShimmerLine(context: context, height: textLineHeight, width: double.infinity * 0.8, spacing: spacing), 
                            SizedBox(height: spacing.xs),
                            _buildShimmerLine(context: context, height: textLineHeight, width: double.infinity * 0.85, spacing: spacing),
                          ],
                        ],
                      ),
                      Align(
                        alignment: Alignment.bottomRight, // Ensure price is at the bottom right
                        child: _buildShimmerLine(context: context, height: priceHeight, width: priceWidth, spacing: spacing), 
                      ),
                    ],
                  ),
                ),
              
            ],
          ),
        ),
      )
    );
  }
} 