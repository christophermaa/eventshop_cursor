import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:go_router/go_router.dart';

/// {@template hero_section_widget}
/// A widget to display a featured event in a prominent "hero" section.
///
/// It showcases a single event with a large background image, title,
/// short description, and a call-to-action button. This widget does not
/// display the price.
/// {@endtemplate}
class HeroSectionWidget extends StatelessWidget {
  /// The event data model to display.
  final EventModel event;

  /// {@macro hero_section_widget}
  const HeroSectionWidget({
    super.key,
    required this.event,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    // Determine a suitable short description.
    // Prioritize shortSummary, then fallback to descriptionHtml (needs trimming/parsing if HTML).
    String displayDescription = event.shortSummary?.trim() ?? '';
    if (displayDescription.isEmpty && event.descriptionHtml != null) {
      // Basic HTML tag stripping and trimming for display.
      // For robust HTML parsing, a package like html might be needed,
      // but for a short description, this might suffice.
      displayDescription = event.descriptionHtml!
          .replaceAll(RegExp(r'<[^>]*>|&nbsp;'), ' ') // Remove HTML tags and &nbsp;
          .replaceAll(RegExp(r'\s+'), ' ') // Replace multiple spaces with single
          .trim();
      // Truncate if too long
      const maxLength = 150; // Max length for description in hero
      if (displayDescription.length > maxLength) {
        displayDescription = '${displayDescription.substring(0, maxLength)}...';
      }
    }

    return Card(
      margin: EdgeInsets.symmetric(horizontal: spacing.edge, vertical: spacing.m), // Use spacing.edge
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
      ),
      elevation: 4.0, // Default Material elevation for medium emphasis
      child: AspectRatio(
        aspectRatio: 16 / 9, // Common aspect ratio for hero images
        child: Stack(
          children: [
            // Background Image
            if (event.mainImageUrl != null && event.mainImageUrl!.isNotEmpty)
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: event.mainImageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Center(child: CircularProgressIndicator(color: colorScheme.primary)),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: Icon(Icons.broken_image_rounded, size: spacing.iconSizeLarge, color: colorScheme.errorContainer),
                  ),
                ),
              )
            else
              Positioned.fill(
                child: Container(
                  color: colorScheme.surfaceContainerHighest,
                  child: Icon(Icons.image_outlined, size: spacing.iconSizeLarge, color: colorScheme.onSurfaceVariant.withOpacity(0.5)),
                ),
              ),

            // Gradient Overlay for text readability
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.7), // Darker at the bottom
                      Colors.black.withOpacity(0.5),
                      Colors.transparent, // Fades to transparent at the top
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),
            ),

            // Content
            Positioned(
              bottom: spacing.cardPadding,
              left: spacing.cardPadding,
              right: spacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    event.title,
                    style: textTheme.headlineSmall?.copyWith(
                      color: Colors.white, // Ensure text is visible on image
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 4.0,
                          color: Colors.black.withOpacity(0.5),
                          offset: const Offset(1.0, 1.0),
                        ),
                      ]
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (displayDescription.isNotEmpty) ...[
                    SizedBox(height: spacing.s),
                    Text(
                      displayDescription,
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                         shadows: [
                          Shadow(
                            blurRadius: 2.0,
                            color: Colors.black.withOpacity(0.7),
                            offset: const Offset(1.0, 1.0),
                          ),
                        ]
                      ),
                      maxLines: 3, // Allow a bit more text for description
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  SizedBox(height: spacing.m),
                  ElevatedButton(
                    onPressed: () {
                      context.push('/event-details/${event.id}');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      padding: EdgeInsets.symmetric(horizontal: spacing.l, vertical: spacing.s),
                    ),
                    // TODO: Localize
                    child: Text(event.isTrip ? 'Explore Trip' : 'View Details'), 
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