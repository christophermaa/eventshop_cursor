import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';

/// {@template event_bar_shimmer}
/// A shimmer placeholder for EventBarWidget (search list view).
/// {@endtemplate}
class EventBarShimmer extends StatelessWidget {
  final double height;
  final double imageAspectRatio;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  /// {@macro event_bar_shimmer}
  const EventBarShimmer({
    Key? key,
    this.height = 68,
    this.imageAspectRatio = 16 / 9,
    this.borderRadius = 12,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final EdgeInsetsGeometry effectivePadding = padding ?? EdgeInsets.symmetric(horizontal: theme.extension<AppSpacing>()?.edge ?? 16, vertical: 4);
    final double effectiveHeight = height;
    return Padding(
      padding: effectivePadding,
      child: SizedBox(
        height: effectiveHeight + 4,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --- Image shimmer ---
            ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: Shimmer.fromColors(
                baseColor: colorScheme.surfaceVariant,
                highlightColor: colorScheme.surface,
                child: Container(
                  width: effectiveHeight * imageAspectRatio * 1.1,
                  height: effectiveHeight * 1.1,
                  color: colorScheme.surfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // --- Text shimmer ---
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title shimmer
                  Shimmer.fromColors(
                    baseColor: colorScheme.surfaceVariant,
                    highlightColor: colorScheme.surface,
                    child: Container(
                      height: 16,
                      width: 120,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtitle shimmer
                  Shimmer.fromColors(
                    baseColor: colorScheme.surfaceVariant,
                    highlightColor: colorScheme.surface,
                    child: Container(
                      height: 12,
                      width: 80,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Category/price shimmer
                  Shimmer.fromColors(
                    baseColor: colorScheme.surfaceVariant,
                    highlightColor: colorScheme.surface,
                    child: Container(
                      height: 10,
                      width: 60,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceVariant,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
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