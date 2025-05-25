import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/material.dart'; // For DateTimeRange
// import 'package:eventshop_cursor/core/models/enums.dart'; // REMOVE: No longer using TourType and ActivityLevel from here
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';

/// Represents a range of prices in cents.
@immutable
class PriceRange extends Equatable {
  final int? minPriceCents;
  final int? maxPriceCents;

  const PriceRange({this.minPriceCents, this.maxPriceCents});

  PriceRange copyWith({
    int? minPriceCents,
    int? maxPriceCents,
  }) {
    return PriceRange(
      minPriceCents: minPriceCents ?? this.minPriceCents,
      maxPriceCents: maxPriceCents ?? this.maxPriceCents,
    );
  }

  @override
  List<Object?> get props => [minPriceCents, maxPriceCents];
}

/// Represents the filter criteria for fetching a list of events.
///
/// This model can be expanded to include more filtering options such as
/// date ranges, categories, location, price ranges, etc.
/// For now, it includes filters based on the new trip-specific ENUMs.
///
/// When used in API calls (e.g., to Supabase), these filter values would be
/// translated into appropriate query parameters (e.g., `.eq('tour_type', tourType.toJson())`).
@immutable
class EventFilterModel extends Equatable {
  /// A set of unique category IDs to filter by.
  final Set<String>? categoryIds;

  /// A set of [TourTypeEnum] to filter by.
  final Set<TourTypeEnum>? tourTypes;

  /// A set of [ActivityLevelEnum] to filter by.
  final Set<ActivityLevelEnum>? activityLevels;

  /// A search term for basic keyword search (future integration).
  final String? searchTerm;

  /// A date range to filter events by (future integration).
  final DateTimeRange? dateRange;

  /// A price range (in cents) to filter events by.
  final PriceRange? priceRange;

  // TODO: Add other potential filters as needed:
  // final String? categoryId;
  // final String? searchTerm;
  // final DateTime? dateFrom;
  // final DateTime? dateTo;
  // final double? maxPrice;
  // final bool? isFree;

  /// Creates an instance of [EventFilterModel].
  const EventFilterModel({
    this.categoryIds,
    this.tourTypes,
    this.activityLevels,
    this.searchTerm,
    this.dateRange,
    this.priceRange,
  });

  /// Creates an empty filter model (no filters applied).
  const EventFilterModel.empty() : 
    categoryIds = null,
    tourTypes = null,
    activityLevels = null,
    searchTerm = null,
    dateRange = null,
    priceRange = null;

  /// Creates an initial/default instance of [EventFilterModel].
  const EventFilterModel.initial() :
    categoryIds = const {},
    tourTypes = const {},
    activityLevels = const {},
    searchTerm = null,
    dateRange = null,
    priceRange = null;

  /// Creates a copy of this [EventFilterModel] but with the given fields
  /// replaced with the new values.
  EventFilterModel copyWith({
    Set<String>? categoryIds,
    Set<TourTypeEnum>? tourTypes,
    Set<ActivityLevelEnum>? activityLevels,
    String? searchTerm,
    DateTimeRange? dateRange,
    PriceRange? priceRange,
  }) {
    return EventFilterModel(
      categoryIds: categoryIds ?? this.categoryIds,
      tourTypes: tourTypes ?? this.tourTypes,
      activityLevels: activityLevels ?? this.activityLevels,
      searchTerm: searchTerm ?? this.searchTerm,
      dateRange: dateRange ?? this.dateRange,
      priceRange: priceRange ?? this.priceRange,
    );
  }

  /// Returns `true` if no filters are set.
  bool get isEmpty => tourTypes == null && activityLevels == null && categoryIds == null && searchTerm == null && dateRange == null && priceRange == null;

  @override
  List<Object?> get props => [
        categoryIds,
        tourTypes,
        activityLevels,
        searchTerm,
        dateRange,
        priceRange,
      ];
} 