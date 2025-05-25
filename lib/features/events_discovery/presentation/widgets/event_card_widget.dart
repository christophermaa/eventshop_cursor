import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_model.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:intl/intl.dart'; // For date and currency formatting
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Import AppSpacing
import 'package:eventshop_cursor/shared/widgets/buttons/favorite_icon_widget.dart'; // Import FavoriteIconWidget

/// {@template event_card_widget}
/// A widget that displays a summary of an event or trip.
///
/// This card is designed to be responsive and show key information
/// at a glance, with more details for trip-type events.
/// It adapts its content display based on available height.
/// {@endtemplate}
class EventCardWidget extends StatelessWidget {
  /// The event data model to display.
  final EventModel event;

  /// Optional callback when the card is tapped.
  final VoidCallback? onTap;

  /// Flag to indicate if the card is being displayed in a list view context,
  /// which might trigger different styling (e.g., larger fonts).
  final bool isListView;

  /// {@macro event_card_widget}
  const EventCardWidget({
    super.key,
    required this.event,
    this.onTap,
    this.isListView = false, // Default to false
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    // --- FONT SIZE ADJUSTMENT FACTOR FOR LIST VIEW ---
    // Change this factor to make list view fonts larger or smaller compared to grid view.
    // 1.0 means no change. 1.2 means 20% larger.
    const double listViewFontScaleFactor = 1.15; 

    // Date Formatting Logic
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(event.startDatetime.year, event.startDatetime.month, event.startDatetime.day);

    final bool isMultiDay = event.startDatetime.day != event.endDatetime.day ||
                          event.startDatetime.month != event.endDatetime.month ||
                          event.startDatetime.year != event.endDatetime.year;

    String combinedDateAndTimeDisplay;
    if (isMultiDay) { // For multi-day events (including trips)
      combinedDateAndTimeDisplay = '${DateFormat('dd.MM.yyyy').format(event.startDatetime)} - ${DateFormat('dd.MM.yyyy').format(event.endDatetime)}';
    } else { // For single-day events
      String datePart;
      if (eventDate == today) {
        datePart = 'Today'; // TODO: Localize
      } else {
        datePart = DateFormat('E, dd.MM.yyyy').format(event.startDatetime); // Short weekday
      }
      final String timePart = DateFormat('HH:mm').format(event.startDatetime); // 24-hour format
      combinedDateAndTimeDisplay = '$datePart • $timePart'; // Use bullet point as separator
    }

    // Price Formatting Logic
    String priceDisplay = event.isFree
        ? 'Free' // TODO: Localize
        : event.lowestTicketPriceCents != null
            ? NumberFormat.currency(
                symbol: '€', 
                decimalDigits: (event.lowestTicketPriceCents! % 100 == 0) ? 0 : 2,
              ).format(event.lowestTicketPriceCents! / 100)
            : 'Price N/A'; // TODO: Localize

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Event Image with Favorite Icon
            Stack(
              children: [
                _buildImageSection(context, spacing),
                Positioned(
                  top: spacing.s,
                  right: spacing.s,
                  child: FavoriteIconWidget(),
                ),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                return Padding(
                  padding: EdgeInsets.all(spacing.cardPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min, 
                    children: [
                      Text(
                        event.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          // Conditionally adjust font size for list view
                          fontSize: isListView 
                              ? (textTheme.titleMedium?.fontSize ?? 16) * listViewFontScaleFactor 
                              : textTheme.titleMedium?.fontSize,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: spacing.s), // Reduced space after title slightly

                      // Date and Location Section
                      _buildDateTimeLocationRow(
                        context: context, 
                        dateTimeText: combinedDateAndTimeDisplay, 
                        locationText: event.locationName != null || event.locationAddressCity != null 
                            ? '${event.locationName ?? ''}${event.locationName != null && event.locationAddressCity != null ? ', ' : ''}${event.locationAddressCity ?? ''}' 
                            : null,
                        isListView: isListView,
                        listViewFontScaleFactor: listViewFontScaleFactor,
                      ),
                      
                      // Chips and Price Row (moved to bottom)
                      Padding(
                        padding: EdgeInsets.only(top: spacing.m), // Consistently use spacing.m for more space
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end, // Align items to the bottom of the row
                          children: [
                            Expanded(
                              child: _buildChipsRow(
                                context, 
                                colorScheme, 
                                textTheme, 
                                spacing, 
                                isListView,
                                listViewFontScaleFactor
                              ),
                            ),
                            SizedBox(width: spacing.s), // Space between chips and price
                            Text(
                              priceDisplay,
                              style: textTheme.titleSmall?.copyWith(
                                color: textTheme.bodyMedium?.color,
                                fontWeight: event.isFree ? FontWeight.bold : FontWeight.normal, // Conditional bolding
                                // Conditionally adjust font size for list view
                                fontSize: isListView
                                    ? (textTheme.titleSmall?.fontSize ?? 14) * listViewFontScaleFactor
                                    : textTheme.titleSmall?.fontSize,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeLocationRow({
    required BuildContext context,
    required String dateTimeText, 
    String? locationText,
    required bool isListView,
    required double listViewFontScaleFactor,
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateTimeText,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
            // Conditionally adjust font size for list view
            fontSize: isListView
                ? (textTheme.bodySmall?.fontSize ?? 12) * listViewFontScaleFactor
                : textTheme.bodySmall?.fontSize,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        if (locationText != null && locationText.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: spacing.xs), // Keep small padding if location exists
            child: Text(
              locationText,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                // Conditionally adjust font size for list view
                fontSize: isListView
                    ? (textTheme.bodySmall?.fontSize ?? 12) * listViewFontScaleFactor
                    : textTheme.bodySmall?.fontSize,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }

  Widget _buildImageSection(BuildContext context, AppSpacing spacing) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(spacing.borderRadiusLarge), 
        topRight: Radius.circular(spacing.borderRadiusLarge),
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: event.mainImageUrl != null && event.mainImageUrl!.isNotEmpty
            ? CachedNetworkImage(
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
              )
            : Container(
                color: colorScheme.surfaceContainerHighest, 
                child: Icon(Icons.image_outlined, size: spacing.iconSizeLarge, color: colorScheme.onSurfaceVariant.withOpacity(0.5)),
              ),
      ),
    );
  }

  Widget _buildChipsRow(
    BuildContext context, 
    ColorScheme colorScheme, 
    TextTheme textTheme, 
    AppSpacing spacing, 
    bool isListView,
    double listViewFontScaleFactor
  ) {
    final List<Widget> chips = [];

    // Primary Category Chip
    if (event.primaryCategoryName != null) {
      chips.add(Chip(
        label: Text(event.primaryCategoryName!),
        backgroundColor: colorScheme.primaryContainer, // Theme primary container color
        labelStyle: textTheme.labelSmall?.copyWith(
          color: colorScheme.onPrimaryContainer,
          // Conditionally adjust font size for list view
          fontSize: isListView 
              ? (textTheme.labelSmall?.fontSize ?? 10) * listViewFontScaleFactor
              : textTheme.labelSmall?.fontSize,
        ), // Text color for primary container
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0), 
        labelPadding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 0.0), 
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact, 
      ));
    }

    // Secondary Category Chips
    for (final categoryName in event.secondaryCategoryNames) {
      chips.add(Chip(
        label: Text(categoryName),
        backgroundColor: Colors.transparent, // No fill
        shape: StadiumBorder(side: BorderSide(color: colorScheme.outline)), // Outline style
        labelStyle: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          // Conditionally adjust font size for list view
          fontSize: isListView 
              ? (textTheme.labelSmall?.fontSize ?? 10) * listViewFontScaleFactor
              : textTheme.labelSmall?.fontSize,
        ), // Text color for outlined chip
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0), 
        labelPadding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 0.0), 
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ));
    }

    // Tour Type Chip
    if (event.isTrip && 
        event.tripDetails?.tourType != null && 
        event.primaryCategoryName?.toLowerCase() != event.tripDetails!.tourType!.displayName.toLowerCase() &&
        !event.secondaryCategoryNames.any((sc) => sc.toLowerCase() == event.tripDetails!.tourType!.displayName.toLowerCase())) {
      chips.add(Chip(
        label: Text(event.tripDetails!.tourType!.displayName),
        backgroundColor: Colors.transparent, // No fill for consistency with secondary chips
        shape: StadiumBorder(side: BorderSide(color: colorScheme.outline)), // Outline style
        labelStyle: textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          // Conditionally adjust font size for list view
          fontSize: isListView 
              ? (textTheme.labelSmall?.fontSize ?? 10) * listViewFontScaleFactor
              : textTheme.labelSmall?.fontSize,
        ), // Text color for outlined chip
        padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0), 
        labelPadding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 0.0), 
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
      ));
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: spacing.xs, // Reduced horizontal spacing between chips
      runSpacing: spacing.xxs, // Reduced vertical spacing if chips wrap
      children: chips,
    );
  }
} 