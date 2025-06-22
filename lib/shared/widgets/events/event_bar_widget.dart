import 'package:flutter/material.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:country_picker/country_picker.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';

/// Helper to get country name from code using country_picker
String? getCountryNameFromCode(String? code) {
  if (code == null || code.isEmpty) return null;
  final country = Country.tryParse(code);
  return country?.name;
}

/// {@template event_bar_widget}
/// A compact, horizontal bar/card widget for displaying minimal event info.
/// Shows an event image, title, and a single line of secondary info (e.g., city and date).
/// Highly reusable for ranked lists, recommendations, etc.
/// {@endtemplate}
class EventBarWidget extends StatelessWidget {
  final EventModel event;
  final VoidCallback? onTap;
  final double height;
  final double imageAspectRatio;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool showCategory;
  final Widget? leading;
  final Widget? trailing;
  final bool rankedView;
  final int? rankNumber;
  final bool searchListView;

  /// {@macro event_bar_widget}
  const EventBarWidget({
    Key? key,
    required this.event,
    this.onTap,
    this.height = 72,
    this.imageAspectRatio = 16 / 9,
    this.borderRadius = 12,
    this.padding,
    this.showCategory = false,
    this.leading,
    this.trailing,
    this.rankedView = false,
    this.rankNumber,
    this.searchListView = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final double effectiveHeight = height;
    final EdgeInsetsGeometry effectivePadding = padding ?? EdgeInsets.symmetric(horizontal: Theme.of(context).extension<AppSpacing>()?.edge ?? 16, vertical: 4);

    if (rankedView) {
      // --- Ranked View Layout: Badge | Text | Image (image on right) ---
      return Material(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: () {
            if (onTap != null) {
              onTap!();
            } else if (event.slug != null) {
              context.go(RouteNames.eventDetailsPath(event.slug!));
            }
          },
          child: Padding(
            padding: effectivePadding,
            child: SizedBox(
              height: effectiveHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // --- Rank Badge ---
                  if (rankNumber != null) ...[
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      margin: const EdgeInsets.only(right: 12),
                      child: Text(
                        '$rankNumber',
                        style: textTheme.labelLarge?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  // --- Text Info ---
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title ?? 'Untitled Event',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 2, // Allow wrapping for ranked view
                          overflow: TextOverflow.ellipsis,
                          semanticsLabel: event.title,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _buildSecondaryInfo(context),
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          semanticsLabel: _buildSecondaryInfo(context),
                        ),
                        if (showCategory && event.primaryCategoryName != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            event.primaryCategoryName!,
                            style: textTheme.labelSmall?.copyWith(color: colorScheme.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  // --- Event Image on Right ---
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(borderRadius),
                    child: AspectRatio(
                      aspectRatio: imageAspectRatio,
                      child: event.mainImageUrl != null && event.mainImageUrl!.isNotEmpty
                          ? Image.network(
                              event.mainImageUrl!,
                              fit: BoxFit.cover,
                              width: effectiveHeight * imageAspectRatio,
                              height: effectiveHeight,
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: colorScheme.surfaceVariant,
                                child: Icon(Icons.image, color: colorScheme.onSurfaceVariant),
                              ),
                            )
                          : Container(
                              color: colorScheme.surfaceVariant,
                              width: effectiveHeight * imageAspectRatio,
                              height: effectiveHeight,
                              child: Icon(Icons.image, color: colorScheme.onSurfaceVariant),
                            ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    // --- Default (non-ranked) layout ---
    return Material(
      color: searchListView ? colorScheme.background : colorScheme.surface,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: () {
  if (onTap != null) {
    onTap!();
  } else if (event.slug != null) {
    context.go(RouteNames.eventDetailsPath(event.slug!));
  }
},

        child: Padding(
          padding: searchListView
              ? _withVerticalPadding(effectivePadding, top: 2, bottom: 2)
              : effectivePadding,
          child: SizedBox(
            height: searchListView ? effectiveHeight + 4 : effectiveHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 8),
                ],
                // --- Event Image ---
                ClipRRect(
                  borderRadius: BorderRadius.circular(borderRadius),
                  child: AspectRatio(
                    aspectRatio: imageAspectRatio,
                    child: event.mainImageUrl != null && event.mainImageUrl!.isNotEmpty
                        ? Image.network(
                            event.mainImageUrl!,
                            fit: BoxFit.cover,
                            width: (searchListView ? height * imageAspectRatio * 1.1 : height * imageAspectRatio),
                            height: (searchListView ? height * 1.1 : height),
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: colorScheme.surfaceVariant,
                              child: Icon(Icons.image, color: colorScheme.onSurfaceVariant),
                            ),
                          )
                        : Container(
                            color: colorScheme.surfaceVariant,
                            width: (searchListView ? height * imageAspectRatio * 1.1 : height * imageAspectRatio),
                            height: (searchListView ? height * 1.1 : height),
                            child: Icon(Icons.image, color: colorScheme.onSurfaceVariant),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                // --- Event Info ---
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- Event Title ---
                      Text(
                        event.title ?? 'Untitled Event',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        semanticsLabel: event.title,
                      ),
                      const SizedBox(height: 4),
                      // --- Location & Date Row (custom for searchListView) ---
                      if (searchListView) ...[
                        Text(
                          _buildSearchListDateLocation(context),
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (event.primaryCategoryName != null) ...[
                              Text(
                                event.primaryCategoryName!,
                                style: textTheme.labelSmall?.copyWith(color: colorScheme.primary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            if (event.primaryCategoryName != null && _getPriceText() != null) ...[
                              const Text(' · ', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                            if (_getPriceText() != null) ...[
                              // Price uses subtitle color unless on sale/discount (future)
                              Text(
                                _getPriceText()!,
                                style: textTheme.labelSmall?.copyWith(color: colorScheme.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ] else ...[
                        // --- Default secondary info for non-searchListView ---
                        Text(
                          _buildSecondaryInfo(context),
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          semanticsLabel: _buildSecondaryInfo(context),
                        ),
                        if (showCategory && event.primaryCategoryName != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            event.primaryCategoryName!,
                            style: textTheme.labelSmall?.copyWith(color: colorScheme.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Custom date/location builder for searchListView
  String _buildSearchListDateLocation(BuildContext context) {
    final city = event.locationAddressCity ?? '';
    final countryName = getCountryNameFromCode(event.locationAddressCountryCode) ?? '';
    final start = event.startDatetime;
    final end = event.endDatetime;
    final now = DateTime.now();
    String dateStr = '';
    if (start != null && end != null && !start.isAtSameMomentAs(end)) {
      // Multi-day event: DD.MM - DD.MM
      final startStr = '${start.day.toString().padLeft(2, '0')}.${start.month.toString().padLeft(2, '0')}';
      final endStr = '${end.day.toString().padLeft(2, '0')}.${end.month.toString().padLeft(2, '0')}';
      dateStr = '$startStr - $endStr';
    } else if (start != null) {
      // Single-day event: WEEKDAY (or TODAY), MMM DD · HH:MM
      final isToday = start.year == now.year && start.month == now.month && start.day == now.day;
      final weekday = isToday ? 'TODAY' : DateFormat('EEE').format(start);
      final monthDay = MaterialLocalizations.of(context).formatShortMonthDay(start);
      final time = '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
      dateStr = '$weekday, $monthDay · $time';
    }
    String location = '';
    if (city.isNotEmpty && countryName.isNotEmpty) {
      location = '$city, $countryName';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (countryName.isNotEmpty) {
      location = countryName;
    }
    if (location.isNotEmpty && dateStr.isNotEmpty) {
      return '$dateStr · $location';
    } else if (location.isNotEmpty) {
      return location;
    } else if (dateStr.isNotEmpty) {
      return dateStr;
    }
    return '';
  }

  /// Returns price as text, or 'Free' if price is 0/null
  String? _getPriceText() {
    if (event.lowestTicketPriceCents == null || event.lowestTicketPriceCents == 0) {
      return 'Free';
    }
    // TODO: Use currency formatting if available
    final euros = (event.lowestTicketPriceCents! / 100).toStringAsFixed(2);
    return '€$euros';
  }

  String _buildSecondaryInfo(BuildContext context) {
    final city = event.locationAddressCity ?? '';
    final countryName = getCountryNameFromCode(event.locationAddressCountryCode) ?? '';
    final date = event.startDatetime != null
        ? MaterialLocalizations.of(context).formatShortMonthDay(event.startDatetime!)
        : '';
    // --- Format: City, Country Name · Date ---
    String location = '';
    if (city.isNotEmpty && countryName.isNotEmpty) {
      location = '$city, $countryName';
    } else if (city.isNotEmpty) {
      location = city;
    } else if (countryName.isNotEmpty) {
      location = countryName;
    }
    if (location.isNotEmpty && date.isNotEmpty) {
      return '$location · $date';
    } else if (location.isNotEmpty) {
      return location;
    } else if (date.isNotEmpty) {
      return date;
    }
    return '';
  }

  /// Helper to override only the vertical padding of an EdgeInsetsGeometry
  EdgeInsetsGeometry _withVerticalPadding(EdgeInsetsGeometry padding, {double? top, double? bottom}) {
    if (padding is EdgeInsets) {
      return EdgeInsets.only(
        left: padding.left,
        right: padding.right,
        top: top ?? padding.top,
        bottom: bottom ?? padding.bottom,
      );
    }
    // Fallback: just use symmetric
    return EdgeInsets.symmetric(
      horizontal: (padding is EdgeInsets) ? (padding.left + padding.right) / 2 : 16,
      vertical: ((top ?? 4) + (bottom ?? 4)) / 2,
    );
  }
} 