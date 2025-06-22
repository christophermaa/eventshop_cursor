import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
// import 'package:eventshop_cursor/features/events_discovery/data/models/event_model.dart'; // Old import
import 'package:eventshop_cursor/shared/models/event_model.dart'; // New shared import
import 'package:intl/intl.dart'; 
import 'package:eventshop_cursor/core/theme/app_theme.dart'; 
import 'package:eventshop_cursor/shared/widgets/buttons/favorite_icon_widget.dart'; 
import 'package:country_picker/country_picker.dart';
import 'package:eventshop_cursor/shared/models/enum/event_category_enum.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';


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
  /// Flag to indicate if the card is in a web/desktop carousel and should show more info.
  final bool isInCarouselWeb;
  /// If provided, forces the card to this fixed height (for web carousel alignment)
  final double? fixedCardHeight;
  /// If true, this card is being shown in the mobile carousel view (compact, no details)
  final bool isInMobileCarousel;

  /// Whether to show the summary/description snippet under the title.
  final bool showSummary;

  /// {@macro event_card_widget}
  const EventCardWidget({
    super.key,
    required this.event,
    this.onTap,
    this.isListView = false, 
    this.isInCarousel = false,
    this.isInCarouselWeb = false,
    this.fixedCardHeight,
    this.isInMobileCarousel = false,
    this.showSummary = false,
  });

  @override
  Widget build(BuildContext context) {
    // Debug: print eventType to diagnose mapping issues
    // ignore: avoid_print
    print('[EventCardWidget] event.eventType: \'${event.eventType}\' mapped to: \'${eventCategoryEnumFromString(event.eventType).displayName}\'');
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
        onTap: () {
  if (onTap != null) {
    onTap!();
  } else if (event.slug != null) {
    // Use context.go for navigation to event details if slug is available
    context.go(RouteNames.eventDetailsPath(event.slug!));
  }
},
        borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
        child: SizedBox(
          height: fixedCardHeight, // Use fixed height if provided
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            children: [
              // --- SECTION 1: Image at the top ---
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
              // --- Main content (sections 2 & 3) ---
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(contentPadding, contentPadding, contentPadding, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      // --- SECTION 2: Base content (title, date/location/country) ---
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: titleBottomSpacing),
                      _buildDateTimeLocationCountryRow(
                        context: context,
                        dateTimeText: combinedDateAndTimeDisplay,
                        city: event.locationAddressCity,
                        countryCode: event.locationAddressCountryCode,
                        locationName: event.locationName,
                        isListView: isListView,
                        isInCarousel: isInCarousel,
                        listViewFontScaleFactor: listViewFontScaleFactor,
                      ),
                      // --- SECTION 3: Details/description (web: below base content, with spacing) ---
                      if ((isInCarouselWeb || isInCarousel || showSummary) && !isInMobileCarousel) ...[
                        const SizedBox(height: 8),
                        (event.shortSummary != null && event.shortSummary!.isNotEmpty)
                            ? Text(
                                event.shortSummary!,
                                style: textTheme.bodySmall,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              )
                            : (event.descriptionHtml != null && event.descriptionHtml!.isNotEmpty)
                                ? Text(
                                    _stripHtmlTags(event.descriptionHtml!),
                                    style: textTheme.bodySmall,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  )
                                : const SizedBox.shrink(),
                      ],
                    ],
                  ),
                ),
              ),
              // --- SECTION 4: Price (bottom right, always at the bottom) ---
              Padding(
                padding: EdgeInsets.fromLTRB(contentPadding, 0, contentPadding, contentPadding),
                child: isInMobileCarousel
                    // --- Mobile carousel: show one subcategory and one tag as text ---
                    ? _buildMobileCategoryTagLine(context)
                    // --- Web/desktop carousel: show subcategory/tag (left) and price (right) in same row ---
                    : _buildWebCategoryTagAndPriceRow(context, priceDisplay, isInCarousel, event),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeLocationCountryRow({
    required BuildContext context,
    required String dateTimeText,
    String? city,
    String? countryCode,
    String? locationName,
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
    final countryName = _getCountryNameFromCode(countryCode);
    String locationText = '';
    if (city != null && city.isNotEmpty && countryName != null && countryName.isNotEmpty) {
      locationText = '$city, $countryName';
    } else if (city != null && city.isNotEmpty) {
      locationText = city;
    } else if (countryName != null && countryName.isNotEmpty) {
      locationText = countryName;
    } else if (locationName != null && locationName.isNotEmpty) {
      locationText = locationName;
    }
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
        if (locationText.isNotEmpty)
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
    
    // --- Image section uses a fixed aspect ratio (16:9) for visual consistency ---
    // To adjust the image aspect ratio for carousel or list, edit here.
    return ClipRRect(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(spacing.borderRadiusLarge), 
        topRight: Radius.circular(spacing.borderRadiusLarge),
      ),
      child: AspectRatio(
        aspectRatio: 16/9, // <-- Edit this for image aspect ratio (carousel or list)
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

    // Use event_type as category chip
    final categoryEnum = eventCategoryEnumFromString(event.eventType);
    final categoryLabel = categoryEnum.displayName;
    if (categoryLabel.isNotEmpty) {
      collectedChips.add(_buildChip(
        context,
        categoryLabel,
        isPrimary: true,
        cornerRadius: chipCornerRadius,
      ));
    }

    // Add secondary categories as chips
    if (event.secondaryCategoryNames.isNotEmpty) {
      for (final secondary in event.secondaryCategoryNames) {
        if (secondary.trim().isNotEmpty) {
          collectedChips.add(_buildChip(
            context,
            secondary,
            isPrimary: false,
            cornerRadius: chipCornerRadius,
          ));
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

  /// Helper to strip HTML tags for display in plain text
  String _stripHtmlTags(String html) {
    final RegExp exp = RegExp(r'<[^>]*>', multiLine: true, caseSensitive: false);
    return html.replaceAll(exp, ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Helper to get country name from code using country_picker
  String? _getCountryNameFromCode(String? code) {
    if (code == null || code.isEmpty) return null;
    final country = Country.tryParse(code);
    return country?.name;
  }

  /// Builds a clean line of text for mobile carousel: one subcategory and one tag (if available)
  Widget _buildMobileCategoryTagLine(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final categoryEnum = eventCategoryEnumFromString(event.eventType);
    String subcategory = categoryEnum.displayName;
    // Placeholder for tag logic (if/when tags are implemented)
    String? tag = null; // TODO: Replace with actual tag logic if available
    if ((subcategory == null || subcategory.isEmpty) && tag == null) return const SizedBox.shrink();
    return Row(
      children: [
        if (subcategory != null && subcategory.isNotEmpty)
          Text(
            subcategory,
            style: textTheme.labelMedium?.copyWith(color: colorScheme.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (subcategory != null && subcategory.isNotEmpty && tag != null)
          const Text(' · ', style: TextStyle(fontWeight: FontWeight.bold)),
        if (tag != null)
          Text(
            tag,
            style: textTheme.labelMedium?.copyWith(color: colorScheme.secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  /// Builds a row for web carousel: subcategory/tag left, price right
  Widget _buildWebCategoryTagAndPriceRow(BuildContext context, String priceDisplay, bool isInCarousel, EventModel event) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final categoryEnum = eventCategoryEnumFromString(event.eventType);
    String subcategory = categoryEnum.displayName;
    // Placeholder for tag logic (if/when tags are implemented)
    String? tag = null; // TODO: Replace with actual tag logic if available
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (subcategory != null && subcategory.isNotEmpty)
          Text(
            subcategory,
            style: textTheme.labelMedium?.copyWith(color: colorScheme.primary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        if (subcategory != null && subcategory.isNotEmpty && tag != null)
          const Text(' · ', style: TextStyle(fontWeight: FontWeight.bold)),
        if (tag != null)
          Text(
            tag,
            style: textTheme.labelMedium?.copyWith(color: colorScheme.secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        // Existing price widget
        const Spacer(),
        Text(
          priceDisplay,
          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}