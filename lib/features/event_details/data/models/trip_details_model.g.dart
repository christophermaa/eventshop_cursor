// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PointDetailsModel _$PointDetailsModelFromJson(Map<String, dynamic> json) =>
    PointDetailsModel(
      time: json['time'] as String?,
      address: json['address'] as String?,
      description: json['description'] as String?,
      instructionsHtml: json['instructions_html'] as String?,
    );

Map<String, dynamic> _$PointDetailsModelToJson(PointDetailsModel instance) =>
    <String, dynamic>{
      'time': instance.time,
      'address': instance.address,
      'description': instance.description,
      'instructions_html': instance.instructionsHtml,
    };

TripDetailsModel _$TripDetailsModelFromJson(
  Map<String, dynamic> json,
) => TripDetailsModel(
  eventId: json['event_id'] as String,
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  destinationCity: json['destination_city'] as String?,
  destinationCountryCode: json['destination_country_code'] as String?,
  itinerarySummaryHtml: json['itinerary_summary_html'] as String?,
  includesTransport: json['includes_transport'] as bool? ?? false,
  includesAccommodation: json['includes_accommodation'] as bool? ?? false,
  minAgeRequirement: (json['min_age_requirement'] as num?)?.toInt(),
  keyDestinationsSummary: (json['key_destinations_summary'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  transportOverviewShort: json['transport_overview_short'] as String?,
  accommodationOverviewShort: json['accommodation_overview_short'] as String?,
  minGroupSize: (json['min_group_size'] as num?)?.toInt(),
  maxGroupSize: (json['max_group_size'] as num?)?.toInt(),
  privateBookingPossible: json['private_booking_possible'] as bool? ?? false,
  tourType: json['tour_type'] == null
      ? TourType.unknown
      : _tourTypeFromJson(json['tour_type'] as String?),
  activityLevel: json['activity_level'] == null
      ? ActivityLevel.unknown
      : _activityLevelFromJson(json['activity_level'] as String?),
  guideLanguages: (json['guide_languages'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  meetingPointDetails: json['meeting_point_details'] == null
      ? null
      : PointDetailsModel.fromJson(
          json['meeting_point_details'] as Map<String, dynamic>,
        ),
  endingPointDetails: json['ending_point_details'] == null
      ? null
      : PointDetailsModel.fromJson(
          json['ending_point_details'] as Map<String, dynamic>,
        ),
  keyInformationSections: (json['key_information_sections'] as List<dynamic>?)
      ?.map(
        (e) => KeyInformationSectionModel.fromJson(e as Map<String, dynamic>),
      )
      .toList(),
);

Map<String, dynamic> _$TripDetailsModelToJson(TripDetailsModel instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'updated_at': instance.updatedAt?.toIso8601String(),
      'destination_city': instance.destinationCity,
      'destination_country_code': instance.destinationCountryCode,
      'itinerary_summary_html': instance.itinerarySummaryHtml,
      'includes_transport': instance.includesTransport,
      'includes_accommodation': instance.includesAccommodation,
      'min_age_requirement': instance.minAgeRequirement,
      'key_destinations_summary': instance.keyDestinationsSummary,
      'transport_overview_short': instance.transportOverviewShort,
      'accommodation_overview_short': instance.accommodationOverviewShort,
      'min_group_size': instance.minGroupSize,
      'max_group_size': instance.maxGroupSize,
      'private_booking_possible': instance.privateBookingPossible,
      'tour_type': _tourTypeToJson(instance.tourType),
      'activity_level': _activityLevelToJson(instance.activityLevel),
      'guide_languages': instance.guideLanguages,
      'meeting_point_details': instance.meetingPointDetails?.toJson(),
      'ending_point_details': instance.endingPointDetails?.toJson(),
      'key_information_sections': instance.keyInformationSections
          ?.map((e) => e.toJson())
          .toList(),
    };
