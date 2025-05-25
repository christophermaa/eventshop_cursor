import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
// import 'package:eventshop_cursor/features/events_discovery/data/models/event_model.dart'; // Old import
import 'package:eventshop_cursor/shared/models/event_model.dart'; // New shared import
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:intl/intl.dart'; 
import 'package:eventshop_cursor/core/theme/app_theme.dart'; 
import 'package:eventshop_cursor/shared/widgets/buttons/favorite_icon_widget.dart'; 

// If EventModel is truly shared or identical, this is fine.
// Otherwise, this card might need to be more generic or expect a specific shared view model.

/// {@template event_card_widget}
/// A SHARED widget that displays a summary of an event or trip.
///
/// This card is designed to be responsive and show key information
/// at a glance, with more details for trip-type events.
/// It adapts its content display based on available height and context (list, carousel).
/// {@endtemplate}
class EventCardWidget extends StatelessWidget {
  /// The event data model to display.
  final EventModel event;

  /// Optional callback when the card is tapped.
  final VoidCallback? onTap;

  /// Flag to indicate if the card is being displayed in a list view context,
  /// which might trigger different styling (e.g., larger fonts).
  final bool isListView;

  /// Flag to indicate if the card is being displayed within a carousel.
  /// This will trigger a more compact layout.
  final bool isInCarousel;

  /// {@macro event_card_widget}
  const EventCardWidget({
    super.key,
    required this.event,
    this.onTap,
    this.isListView = false, 
    this.isInCarousel = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    const double listViewFontScaleFactor = 1.15; 

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final eventDate = DateTime(event.startDatetime.year, event.startDatetime.month, event.startDatetime.day);

    final bool isMultiDay = event.startDatetime.day != event.endDatetime.day ||
                          event.startDatetime.month != event.endDatetime.month ||
                          event.startDatetime.year != event.endDatetime.year;

    String combinedDateAndTimeDisplay;
    if (isMultiDay) { 
      combinedDateAndTimeDisplay = '${DateFormat('dd.MM.yyyy').format(event.startDatetime)} - ${DateFormat('dd.MM.yyyy').format(event.endDatetime)}';
    } else { 
      String datePart;
      if (eventDate == today) {
        datePart = 'Today'; // TODO: Localize
      } else {
        datePart = DateFormat('E, dd.MM.yyyy').format(event.startDatetime); 
      }
      final String timePart = DateFormat('HH:mm').format(event.startDatetime); 
      combinedDateAndTimeDisplay = '$datePart • $timePart'; 
    }

    String priceDisplay = event.isFree
        ? 'Free' // TODO: Localize
        : event.lowestTicketPriceCents != null
            ? NumberFormat.currency(
                symbol: '€', 
                decimalDigits: (event.lowestTicketPriceCents! % 100 == 0) ? 0 : 2,
              ).format(event.lowestTicketPriceCents! / 100)
            : 'Price N/A'; // TODO: Localize
    
    final double contentPadding = isInCarousel ? spacing.s : spacing.cardPadding;
    final double titleBottomSpacing = isInCarousel ? spacing.xs : spacing.s;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                _buildImageSection(context, spacing),
                Positioned(
                  top: isInCarousel ? spacing.xs : spacing.s,
                  right: isInCarousel ? spacing.xs : spacing.s,
                  child: FavoriteIconWidget(iconSize: isInCarousel ? 18 : 22), 
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.all(contentPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: isInCarousel ? MainAxisAlignment.start : MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        event.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: isInCarousel 
                            ? (textTheme.titleSmall?.fontSize ?? 14) 
                            : (isListView 
                              ? (textTheme.titleMedium?.fontSize ?? 16) * listViewFontScaleFactor 
                              : textTheme.titleMedium?.fontSize),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: titleBottomSpacing),
                      _buildDateTimeLocationRow(
                        context: context, 
                        dateTimeText: combinedDateAndTimeDisplay, 
                        locationText: event.locationName != null || event.locationAddressCity != null 
                            ? '${event.locationName ?? ''}${event.locationName != null && event.locationAddressCity != null ? ', ' : ''}${event.locationAddressCity ?? ''}' 
                            : null,
                        isListView: isListView,
                        isInCarousel: isInCarousel,
                        listViewFontScaleFactor: listViewFontScaleFactor,
                      ),
                    ],
                  ),
                  
                  if (!isInCarousel) 
                    Padding(
                      padding: EdgeInsets.only(top: spacing.m), 
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end, 
                        children: [
                          Expanded(
                            child: _buildChipsRow(
                              context,
                            ),
                          ),
                          SizedBox(width: spacing.s), 
                          Text(
                            priceDisplay,
                            style: textTheme.titleSmall?.copyWith(
                              color: textTheme.bodyMedium?.color,
                              fontWeight: event.isFree ? FontWeight.bold : FontWeight.normal, 
                              fontSize: isListView
                                  ? (textTheme.titleSmall?.fontSize ?? 14) * listViewFontScaleFactor
                                  : textTheme.titleSmall?.fontSize,
                            ),
                          ),
                        ],
                      ),
                    )
                  else 
                    Padding(
                     padding: EdgeInsets.only(top: spacing.s), 
                     child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        priceDisplay,
                        style: (isInCarousel ? textTheme.labelSmall : textTheme.titleSmall)?.copyWith(
                          color: textTheme.bodyMedium?.color,
                          fontWeight: event.isFree ? FontWeight.bold : FontWeight.normal,
                        ),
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

  Widget _buildDateTimeLocationRow({
    required BuildContext context,
    required String dateTimeText, 
    String? locationText,
    required bool isListView,
    required bool isInCarousel, 
    required double listViewFontScaleFactor,
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;
    
    final TextStyle? baseStyle = isInCarousel ? textTheme.labelSmall : textTheme.bodySmall;
    final double? scaledFontSize = isInCarousel 
        ? baseStyle?.fontSize 
        : (isListView ? (baseStyle?.fontSize ?? 12) * listViewFontScaleFactor : baseStyle?.fontSize);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dateTimeText,
          style: baseStyle?.copyWith(
            color: colorScheme.onSurfaceVariant,
            fontSize: scaledFontSize,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        if (locationText != null && locationText.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: isInCarousel ? spacing.xxs : spacing.xs), 
            child: Text(
              locationText,
              style: baseStyle?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontSize: scaledFontSize,
              ),
              maxLines: isInCarousel ? 1 : 2, 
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
        aspectRatio: 16/9, 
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

  Widget _buildChipsRow(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;

    List<Widget> collectedChips = [];
    const double chipCornerRadius = 8.0; // Defines the roundness of the rectangular chips

    // 1. Primary Category Chip
    if (event.primaryCategoryName != null && event.primaryCategoryName!.isNotEmpty) {
      collectedChips.add(_buildChip(
        context,
        event.primaryCategoryName!,
        isPrimary: true,
        cornerRadius: chipCornerRadius,
      ));
    }

    // 2. Secondary Category Chips
    // Add only if less than 2 chips are already present
    if (event.secondaryCategoryNames != null) {
      for (var categoryName in event.secondaryCategoryNames!) {
        if (collectedChips.length < 2) { // Max 2 chips total
          collectedChips.add(_buildChip(
            context,
            categoryName,
            isPrimary: false,
            cornerRadius: chipCornerRadius,
          ));
        } else {
          break; // Stop if we already have 2 chips
        }
      }
    }

    if (collectedChips.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const ClampingScrollPhysics(), 
      child: Row(
        children: collectedChips.map((chip) => Padding(
          // Comment: Adjust horizontal spacing between chips here
          padding: EdgeInsets.only(right: spacing.xs), 
          child: chip,
        )).toList(),
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, 
    String label, {
    // Determines if the chip uses primary (filled) or secondary (outline) styling
    required bool isPrimary,
    // Defines the roundness of the chip's corners
    double cornerRadius = 8.0, 
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    // Comment: Adjust default chip label style (e.g., fontSize, fontWeight) here.
    // For example, to make text larger: fontSize: isInCarousel ? 11 : 12,
    final chipLabelStyle = textTheme.labelSmall?.copyWith(
      fontSize: isInCarousel ? 10 : 11, 
    );

    // Comment: Adjust default chip padding (content inside the chip) here.
    // For example, for more horizontal padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0)
    final chipPadding = EdgeInsets.symmetric(
        horizontal: isInCarousel ? spacing.s : spacing.s, 
        vertical: 0, // Keeps chips relatively thin
    );

    if (isPrimary) {
      return Chip(
        label: Text(label),
        // Comment: Customize primary chip's text style directly here if needed
        labelStyle: chipLabelStyle?.copyWith(color: colorScheme.onPrimaryContainer),
        backgroundColor: colorScheme.primaryContainer,
        padding: chipPadding,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(
          // Comment: Modify primary chip's border (e.g., add side: BorderSide(...)) or borderRadius here
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
      );
    } else { // Secondary Chip - Outline only
      return Chip(
        label: Text(label),
        // Comment: Customize secondary chip's text style directly here if needed
        labelStyle: chipLabelStyle?.copyWith(color: colorScheme.onSurfaceVariant), // Neutral theme color
        backgroundColor: Colors.transparent, // Makes chip background transparent
        padding: chipPadding,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        // Comment: Modify secondary chip's border color, width, or borderRadius here
        shape: RoundedRectangleBorder(
          side: BorderSide(color: colorScheme.outline), // Neutral theme outline color
          borderRadius: BorderRadius.circular(cornerRadius),
        ),
      );
    }
  }

  Widget _buildTripDetailChips(BuildContext context, ColorScheme colorScheme, TextTheme textTheme, AppSpacing spacing, bool isListView, double listViewFontScaleFactor, bool isInCarousel) {
    // Since trip-specific chips are not needed on the card at this moment,
    // return an empty widget to satisfy the linter and hide this section.
    return const SizedBox.shrink();
  }
} 