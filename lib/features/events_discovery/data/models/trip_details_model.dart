import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

// import '../../../../core/models/enums.dart'; // REMOVE: No longer using TourType and ActivityLevel from here
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'key_information_section_item_model.dart';
import 'meeting_point_details_model.dart';

/// Represents the detailed information specific to a trip-type event.
/// This model corresponds to the `trip_details` table in the database (schema v2.3.0).
///
/// It includes various fields describing a trip, such as destinations, summaries,
/// transport and accommodation details, group size information, specific tour types,
/// activity levels, guide languages, and structured JSONB content for meeting points
/// and key information sections.
///
/// For API, AI, MCP Server, and A2A compatibility:
/// - ENUM fields (`tourType`, `activityLevel`) provide structured, filterable data.
///   Their string representations in JSON should match the database ENUM values.
/// - JSONB fields (`meetingPointDetails`, `endingPointDetails`, `keyInformationSections`)
///   are parsed into nested models. API documentation must clearly define the expected
///   JSON structures for these fields (as detailed in their respective model classes).
/// - `guideLanguages` and `keyDestinationsSummary` are stored as text arrays in the DB
///   and represented as `List<String>` in Dart.
@immutable
class TripDetailsModel extends Equatable {
  /// The unique identifier of the event this trip detail is associated with.
  /// This is typically used as a foreign key if this model were to be directly
  /// mapped from a table that isn't joined but rather fetched separately.
  /// For now, it's assumed to be part of the parent EventModel structure.
  // final String eventId; // Not directly used if nested within EventModel from a join

  /// The primary city of the trip's destination.
  final String? destinationCity;

  /// The country code (e.g., "FI", "SE") of the trip's destination.
  final String? destinationCountryCode;

  /// A list of key destinations or cities visited during the trip.
  /// Corresponds to `key_destinations_summary` (TEXT[]) in the database.
  final List<String>? keyDestinationsSummary;

  /// A concise summary of the trip's itinerary, potentially with basic HTML formatting.
  /// Consumers should be prepared to sanitize or render HTML appropriately.
  final String? itinerarySummaryHtml;

  /// A short, plain-text summary of the transportation arrangements for the trip.
  /// Example: "Flights from Helsinki, private coach transfers."
  final String? transportOverviewShort;

  /// A short, plain-text summary of the accommodation arrangements for the trip.
  /// Example: "3-star city hotels (3 nights), charming guesthouses (2 nights)."
  final String? accommodationOverviewShort;

  /// Indicates if transport is included as part of the trip package.
  final bool includesTransport;

  /// Indicates if accommodation is included as part of the trip package.
  final bool includesAccommodation;

  /// The minimum age requirement for participants, if any.
  final int? minAgeRequirement;

  /// The minimum number of participants required for the trip to proceed or for group pricing.
  final int? minGroupSize;

  /// The maximum number of participants for this trip or tour.
  final int? maxGroupSize;

  /// Indicates if the tour can be booked exclusively by a private group.
  final bool privateBookingPossible;

  /// The type of tour (e.g., guided, adventure, cultural).
  /// Maps to the `tour_type_enum` PostgreSQL ENUM.
  final TourTypeEnum? tourType;

  /// The physical activity level of the trip (e.g., easy, moderate, strenuous).
  /// Maps to the `activity_level_enum` PostgreSQL ENUM.
  final ActivityLevelEnum? activityLevel;

  /// A list of ISO 639-1 language codes for languages spoken by guides on the trip.
  /// Example: `["en", "es", "fr"]`.
  final List<String>? guideLanguages;

  /// Structured information about the trip's starting point.
  /// Parsed from the `meeting_point_details` JSONB field.
  final MeetingPointDetailsModel? meetingPointDetails;

  /// Structured information about the trip's ending point.
  /// Parsed from the `ending_point_details` JSONB field.
  final MeetingPointDetailsModel? endingPointDetails;

  /// A list of flexible content sections providing key information about the trip.
  /// Parsed from the `key_information_sections` JSONB array.
  final List<KeyInformationSectionItemModel>? keyInformationSections;

  /// Creates an instance of [TripDetailsModel].
  const TripDetailsModel({
    // this.eventId, // If it were a standalone table model
    this.destinationCity,
    this.destinationCountryCode,
    this.keyDestinationsSummary,
    this.itinerarySummaryHtml,
    this.transportOverviewShort,
    this.accommodationOverviewShort,
    required this.includesTransport,
    required this.includesAccommodation,
    this.minAgeRequirement,
    this.minGroupSize,
    this.maxGroupSize,
    required this.privateBookingPossible,
    this.tourType,
    this.activityLevel,
    this.guideLanguages,
    this.meetingPointDetails,
    this.endingPointDetails,
    this.keyInformationSections,
  });

  /// Creates an instance of [TripDetailsModel] from a JSON map.
  ///
  /// This factory is essential for parsing data retrieved from the `trip_details` table,
  /// handling ENUMs, lists, and nested JSONB structures.
  ///
  /// [json]: A map, typically `Map<String, dynamic>`, representing a row from the
  ///         `trip_details` table or a similar JSON object.
  factory TripDetailsModel.fromJson(Map<String, dynamic> json) {
    return TripDetailsModel(
      // eventId: json['event_id'] as String, // If applicable
      destinationCity: json['destination_city'] as String?,
      destinationCountryCode: json['destination_country_code'] as String?,
      keyDestinationsSummary: json['key_destinations_summary'] != null
          ? List<String>.from(json['key_destinations_summary'] as List<dynamic>)
          : null,
      itinerarySummaryHtml: json['itinerary_summary_html'] as String?,
      transportOverviewShort: json['transport_overview_short'] as String?,
      accommodationOverviewShort: json['accommodation_overview_short'] as String?,
      includesTransport: json['includes_transport'] as bool? ?? false,
      includesAccommodation: json['includes_accommodation'] as bool? ?? false,
      minAgeRequirement: json['min_age_requirement'] as int?,
      minGroupSize: json['min_group_size'] as int?,
      maxGroupSize: json['max_group_size'] as int?,
      privateBookingPossible: json['private_booking_possible'] as bool? ?? false,
      tourType: TourTypeEnum.fromString(json['tour_type'] as String?),
      activityLevel: ActivityLevelEnum.fromString(json['activity_level'] as String?),
      guideLanguages: json['guide_languages'] != null
          ? List<String>.from(json['guide_languages'] as List<dynamic>)
          : null,
      meetingPointDetails: json['meeting_point_details'] != null && json['meeting_point_details'] is Map<String, dynamic>
          ? MeetingPointDetailsModel.fromJson(json['meeting_point_details'] as Map<String, dynamic>)
          : null,
      endingPointDetails: json['ending_point_details'] != null && json['ending_point_details'] is Map<String, dynamic>
          ? MeetingPointDetailsModel.fromJson(json['ending_point_details'] as Map<String, dynamic>)
          : null,
      keyInformationSections: json['key_information_sections'] != null && json['key_information_sections'] is List
          ? (json['key_information_sections'] as List<dynamic>)
              .map((item) => KeyInformationSectionItemModel.fromJson(item as Map<String, dynamic>))
              .toList()
          : null,
    );
  }

  /// Converts this [TripDetailsModel] instance to a JSON map.
  ///
  /// Useful for serialization, debugging, or sending data to an API.
  Map<String, dynamic> toJson() {
    return {
      // 'event_id': eventId, // If applicable
      'destination_city': destinationCity,
      'destination_country_code': destinationCountryCode,
      'key_destinations_summary': keyDestinationsSummary,
      'itinerary_summary_html': itinerarySummaryHtml,
      'transport_overview_short': transportOverviewShort,
      'accommodation_overview_short': accommodationOverviewShort,
      'includes_transport': includesTransport,
      'includes_accommodation': includesAccommodation,
      'min_age_requirement': minAgeRequirement,
      'min_group_size': minGroupSize,
      'max_group_size': maxGroupSize,
      'private_booking_possible': privateBookingPossible,
      'tour_type': tourType?.dbValue,
      'activity_level': activityLevel?.dbValue,
      'guide_languages': guideLanguages,
      'meeting_point_details': meetingPointDetails?.toJson(),
      'ending_point_details': endingPointDetails?.toJson(),
      'key_information_sections': keyInformationSections?.map((item) => item.toJson()).toList(),
    };
  }
  
  /// Creates a copy of this [TripDetailsModel] but with the given fields
  /// replaced with the new values.
  TripDetailsModel copyWith({
    // String? eventId,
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
  }) {
    return TripDetailsModel(
      // eventId: eventId ?? this.eventId,
      destinationCity: destinationCity ?? this.destinationCity,
      destinationCountryCode: destinationCountryCode ?? this.destinationCountryCode,
      keyDestinationsSummary: keyDestinationsSummary ?? this.keyDestinationsSummary,
      itinerarySummaryHtml: itinerarySummaryHtml ?? this.itinerarySummaryHtml,
      transportOverviewShort: transportOverviewShort ?? this.transportOverviewShort,
      accommodationOverviewShort: accommodationOverviewShort ?? this.accommodationOverviewShort,
      includesTransport: includesTransport ?? this.includesTransport,
      includesAccommodation: includesAccommodation ?? this.includesAccommodation,
      minAgeRequirement: minAgeRequirement ?? this.minAgeRequirement,
      minGroupSize: minGroupSize ?? this.minGroupSize,
      maxGroupSize: maxGroupSize ?? this.maxGroupSize,
      privateBookingPossible: privateBookingPossible ?? this.privateBookingPossible,
      tourType: tourType ?? this.tourType,
      activityLevel: activityLevel ?? this.activityLevel,
      guideLanguages: guideLanguages ?? this.guideLanguages,
      meetingPointDetails: meetingPointDetails ?? this.meetingPointDetails,
      endingPointDetails: endingPointDetails ?? this.endingPointDetails,
      keyInformationSections: keyInformationSections ?? this.keyInformationSections,
    );
  }

  @override
  List<Object?> get props => [
        // eventId,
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
} 