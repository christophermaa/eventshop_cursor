import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

import '../../../../core/models/enums.dart';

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
  /// Filter by the type of tour (e.g., guided, adventure).
  final TourType? tourType;

  /// Filter by the activity level of the event/trip (e.g., easy, moderate).
  final ActivityLevel? activityLevel;

  // TODO: Add other potential filters as needed:
  // final String? categoryId;
  // final String? searchTerm;
  // final DateTime? dateFrom;
  // final DateTime? dateTo;
  // final double? maxPrice;
  // final bool? isFree;

  /// Creates an instance of [EventFilterModel].
  const EventFilterModel({
    this.tourType,
    this.activityLevel,
  });

  /// Creates an empty filter model (no filters applied).
  const EventFilterModel.empty() : 
    tourType = null,
    activityLevel = null;

  /// Creates a copy of this [EventFilterModel] but with the given fields
  /// replaced with the new values.
  EventFilterModel copyWith({
    TourType? tourType,
    ActivityLevel? activityLevel,
  }) {
    return EventFilterModel(
      tourType: tourType ?? this.tourType,
      activityLevel: activityLevel ?? this.activityLevel,
    );
  }

  /// Returns `true` if no filters are set.
  bool get isEmpty => tourType == null && activityLevel == null;

  @override
  List<Object?> get props => [tourType, activityLevel];
} 