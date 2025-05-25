import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Import AppSpacing

/// {@template event_card_shimmer}
/// A widget that displays a shimmer loading effect, mimicking the layout of [EventCardWidget].
///
/// Used to provide a smooth loading experience while event data is being fetched.
/// {@endtemplate}
class EventCardShimmer extends StatelessWidget {
  /// {@macro event_card_shimmer}
  const EventCardShimmer({super.key});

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

    return Shimmer.fromColors(
      baseColor: shimmerBaseColor,
      highlightColor: shimmerHighlightColor,
      child: Card(
        // CardTheme from AppTheme will define margin, elevation, shape, color
        // margin: EdgeInsets.symmetric(horizontal: spacing.edge, vertical: spacing.s),
        // clipBehavior: Clip.antiAlias, // CardTheme should handle this if needed
        // shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(spacing.borderRadiusLarge)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Placeholder
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(spacing.borderRadiusLarge), 
                topRight: Radius.circular(spacing.borderRadiusLarge),
              ),
              child: Container(
                height: 200, // Approximate height of the image in EventCardWidget
                color: colorScheme.surfaceContainerHighest, // Match shimmer line color
              ),
            ),
            // Content Placeholder
            Padding(
              padding: EdgeInsets.all(spacing.cardPadding), // Use AppSpacing
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildShimmerLine(context: context, height: 20, width: double.infinity, spacing: spacing), // Title
                  SizedBox(height: spacing.s), // Use AppSpacing
                  _buildShimmerLine(context: context, height: 14, width: double.infinity * 0.7, spacing: spacing), // Date/Time
                  SizedBox(height: spacing.xs), // Use AppSpacing
                  _buildShimmerLine(context: context, height: 14, width: double.infinity * 0.5, spacing: spacing), // Location
                  SizedBox(height: spacing.s),
                  _buildShimmerLine(context: context, height: 12, width: double.infinity * 0.9, spacing: spacing), // Summary line 1
                  SizedBox(height: spacing.xs),
                  _buildShimmerLine(context: context, height: 12, width: double.infinity * 0.8, spacing: spacing), // Summary line 2
                  SizedBox(height: spacing.xs),
                  _buildShimmerLine(context: context, height: 12, width: double.infinity * 0.85, spacing: spacing),// Summary line 3
                  SizedBox(height: spacing.l),
                  Align(
                    alignment: Alignment.centerRight,
                    child: _buildShimmerLine(context: context, height: 18, width: 60, spacing: spacing), // Price
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 