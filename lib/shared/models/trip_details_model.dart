import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
// import 'package:eventshop_cursor/features/events_discovery/data/models/key_information_section_item_model.dart'; // Old
// import 'package:eventshop_cursor/features/events_discovery/data/models/meeting_point_details_model.dart'; // Old
import 'package:eventshop_cursor/shared/models/key_information_section_item_model.dart'; // New
import 'package:eventshop_cursor/shared/models/meeting_point_details_model.dart'; // New

/// {@template trip_details_model}
/// Represents detailed information specific to trip-type events.
///
/// This model corresponds to the `trip_details` table in the database and is
/// typically nested within the main [EventModel] for events that are trips.
/// It includes ENUMs for `tourType` and `activityLevel`, and parses JSONB fields
/// like `keyInformationSections` and `meetingPointDetails` into structured Dart objects.
/// {@endtemplate}
@immutable
class TripDetailsModel extends Equatable {
  /// The unique identifier of the event this trip detail belongs to.
  final String eventId;

  /// The primary destination city for the trip, if applicable.
  final String? destinationCity;

  /// The ISO country code of the primary destination (e.g., "FI", "SE").
  final String? destinationCountryCode;

  /// A summary list of key destinations visited during the trip.
  /// Example: `["Paris", "Rome", "Barcelona"]`.
  final List<String>? keyDestinationsSummary;

  /// A concise summary of the trip's itinerary, potentially with basic HTML formatting.
  final String? itinerarySummaryHtml;

  /// A short plain-text summary of transportation arrangements.
  /// Example: "Flights from Helsinki, private coach transfers."
  final String? transportOverviewShort;

  /// A short plain-text summary of accommodation arrangements.
  /// Example: "3-star city hotels (3 nights), charming guesthouses (2 nights)."
  final String? accommodationOverviewShort;

  /// Indicates if transportation is included as part of the trip package.
  final bool includesTransport;

  /// Indicates if accommodation is included as part of the trip package.
  final bool includesAccommodation;

  /// Minimum age requirement for participants, if any.
  final int? minAgeRequirement;

  /// Minimum number of participants for the trip to proceed or for group pricing.
  final int? minGroupSize;

  /// Maximum participant capacity for this specific trip or tour.
  final int? maxGroupSize;

  /// Indicates if the tour can be booked exclusively by a private group.
  final bool privateBookingPossible;

  /// The type of tour (e.g., guided, adventure, culinary).
  /// Uses the [TourTypeEnum].
  final TourTypeEnum? tourType;

  /// The physical activity level of the trip (e.g., easy, moderate, strenuous).
  /// Uses the [ActivityLevelEnum].
  final ActivityLevelEnum? activityLevel;

  /// A list of ISO 639-1 language codes for languages spoken by guides.
  /// Example: `["en", "es", "fr"]`.
  final List<String>? guideLanguages;

  /// Structured information for the trip's starting point.
  final MeetingPointDetailsModel? meetingPointDetails;

  /// Structured information for the trip's ending point.
  final MeetingPointDetailsModel? endingPointDetails;

  /// A list of flexible sections for detailed trip information.
  /// Examples: "What's Included", "What to Bring", "Safety Guidelines".
  /// Parsed into a list of [KeyInformationSectionItemModel].
  final List<KeyInformationSectionItemModel>? keyInformationSections;

  /// {@macro trip_details_model}
  const TripDetailsModel({
    required this.eventId,
    this.destinationCity,
    this.destinationCountryCode,
    this.keyDestinationsSummary,
    this.itinerarySummaryHtml,
    this.transportOverviewShort,
    this.accommodationOverviewShort,
    this.includesTransport = false,
    this.includesAccommodation = false,
    this.minAgeRequirement,
    this.minGroupSize,
    this.maxGroupSize,
    this.privateBookingPossible = false,
    this.tourType,
    this.activityLevel,
    this.guideLanguages,
    this.meetingPointDetails,
    this.endingPointDetails,
    this.keyInformationSections,
  });

  /// Creates a [TripDetailsModel] from a JSON map.
  factory TripDetailsModel.fromJson(Map<String, dynamic> json) {
    return TripDetailsModel(
      eventId: json['event_id'] as String,
      destinationCity: json['destination_city'] as String?,
      destinationCountryCode: json['destination_country_code'] as String?,
      keyDestinationsSummary: (json['key_destinations_summary'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      itinerarySummaryHtml: json['itinerary_summary_html'] as String?,
      transportOverviewShort: json['transport_overview_short'] as String?,
      accommodationOverviewShort: json['accommodation_overview_short'] as String?,
      includesTransport: json['includes_transport'] as bool? ?? false,
      includesAccommodation: json['includes_accommodation'] as bool? ?? false,
      minAgeRequirement: json['min_age_requirement'] as int?,
      minGroupSize: json['min_group_size'] as int?,
      maxGroupSize: json['max_group_size'] as int?,
      privateBookingPossible: json['private_booking_possible'] as bool? ?? false,
      tourType: json['tour_type'] != null 
          ? TourTypeEnum.fromString(json['tour_type'] as String)
          : null,
      activityLevel: json['activity_level'] != null
          ? ActivityLevelEnum.fromString(json['activity_level'] as String)
          : null,
      guideLanguages: (json['guide_languages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      meetingPointDetails: json['meeting_point_details'] != null && json['meeting_point_details'] is Map<String, dynamic>
          ? MeetingPointDetailsModel.fromJson(json['meeting_point_details'] as Map<String, dynamic>)
          : null,
      endingPointDetails: json['ending_point_details'] != null && json['ending_point_details'] is Map<String, dynamic>
          ? MeetingPointDetailsModel.fromJson(json['ending_point_details'] as Map<String, dynamic>)
          : null,
      keyInformationSections: (json['key_information_sections'] as List<dynamic>?)
          ?.map((e) => KeyInformationSectionItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
  
  /// Creates a copy of this [TripDetailsModel] but with the given fields
  /// replaced with the new values.
  TripDetailsModel copyWith({
    String? eventId,
    String? destinationCity,
    String? destinationCountryCode,
    List<String>? keyDestinationsSummary,
    String? itinerarySummaryHtml,
    String? transportOverviewShort,
    String? accommodationOverviewShort,
    bool? includesTransport,
    bool? includesAccommodation,
    int? minAgeRequirement,
    int? minGroupSize,
    int? maxGroupSize,
    bool? privateBookingPossible,
    TourTypeEnum? tourType,
    ActivityLevelEnum? activityLevel,
    List<String>? guideLanguages,
    MeetingPointDetailsModel? meetingPointDetails,
    MeetingPointDetailsModel? endingPointDetails,
    List<KeyInformationSectionItemModel>? keyInformationSections,
    bool allowNullDestinationCity = false,
    bool allowNullDestinationCountryCode = false,
    bool allowNullKeyDestinationsSummary = false,
    bool allowNullItinerarySummaryHtml = false,
    bool allowNullTransportOverviewShort = false,
    bool allowNullAccommodationOverviewShort = false,
    bool allowNullMinAgeRequirement = false,
    bool allowNullMinGroupSize = false,
    bool allowNullMaxGroupSize = false,
    bool allowNullTourType = false,
    bool allowNullActivityLevel = false,
    bool allowNullGuideLanguages = false,
    bool allowNullMeetingPointDetails = false,
    bool allowNullEndingPointDetails = false,
    bool allowNullKeyInformationSections = false,
  }) {
    return TripDetailsModel(
      eventId: eventId ?? this.eventId,
      destinationCity: allowNullDestinationCity ? destinationCity : destinationCity ?? this.destinationCity,
      destinationCountryCode: allowNullDestinationCountryCode ? destinationCountryCode : destinationCountryCode ?? this.destinationCountryCode,
      keyDestinationsSummary: allowNullKeyDestinationsSummary ? keyDestinationsSummary : keyDestinationsSummary ?? this.keyDestinationsSummary,
      itinerarySummaryHtml: allowNullItinerarySummaryHtml ? itinerarySummaryHtml : itinerarySummaryHtml ?? this.itinerarySummaryHtml,
      transportOverviewShort: allowNullTransportOverviewShort ? transportOverviewShort : transportOverviewShort ?? this.transportOverviewShort,
      accommodationOverviewShort: allowNullAccommodationOverviewShort ? accommodationOverviewShort : accommodationOverviewShort ?? this.accommodationOverviewShort,
      includesTransport: includesTransport ?? this.includesTransport,
      includesAccommodation: includesAccommodation ?? this.includesAccommodation,
      minAgeRequirement: allowNullMinAgeRequirement ? minAgeRequirement : minAgeRequirement ?? this.minAgeRequirement,
      minGroupSize: allowNullMinGroupSize ? minGroupSize : minGroupSize ?? this.minGroupSize,
      maxGroupSize: allowNullMaxGroupSize ? maxGroupSize : maxGroupSize ?? this.maxGroupSize,
      privateBookingPossible: privateBookingPossible ?? this.privateBookingPossible,
      tourType: allowNullTourType ? tourType : tourType ?? this.tourType,
      activityLevel: allowNullActivityLevel ? activityLevel : activityLevel ?? this.activityLevel,
      guideLanguages: allowNullGuideLanguages ? guideLanguages : guideLanguages ?? this.guideLanguages,
      meetingPointDetails: allowNullMeetingPointDetails ? meetingPointDetails : meetingPointDetails ?? this.meetingPointDetails,
      endingPointDetails: allowNullEndingPointDetails ? endingPointDetails : endingPointDetails ?? this.endingPointDetails,
      keyInformationSections: allowNullKeyInformationSections ? keyInformationSections : keyInformationSections ?? this.keyInformationSections,
    );
  }

  @override
  List<Object?> get props => [
        eventId,
        destinationCity,
        destinationCountryCode,
        keyDestinationsSummary,
        itinerarySummaryHtml,
        transportOverviewShort,
        accommodationOverviewShort,
        includesTransport,
        includesAccommodation,
        minAgeRequirement,
        minGroupSize,
        maxGroupSize,
        privateBookingPossible,
        tourType,
        activityLevel,
        guideLanguages,
        meetingPointDetails,
        endingPointDetails,
        keyInformationSections,
      ];

  @override
  String toString() {
    return 'TripDetailsModel(eventId: $eventId, destinationCity: $destinationCity, ...etc.)'; // Truncated for brevity
  }
} 