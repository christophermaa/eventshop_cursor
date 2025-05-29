// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_details_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TripDetailsModel _$TripDetailsModelFromJson(Map<String, dynamic> json) =>
    TripDetailsModel(
      eventId: json['eventId'] as String,
      destinationCity: json['destinationCity'] as String?,
      destinationCountryCode: json['destinationCountryCode'] as String?,
      keyDestinationsSummary: (json['keyDestinationsSummary'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      itinerarySummaryHtml: json['itinerarySummaryHtml'] as String?,
      transportOverviewShort: json['transportOverviewShort'] as String?,
      accommodationOverviewShort: json['accommodationOverviewShort'] as String?,
      includesTransport: json['includesTransport'] as bool? ?? false,
      includesAccommodation: json['includesAccommodation'] as bool? ?? false,
      minAgeRequirement: (json['minAgeRequirement'] as num?)?.toInt(),
      minGroupSize: (json['minGroupSize'] as num?)?.toInt(),
      maxGroupSize: (json['maxGroupSize'] as num?)?.toInt(),
      privateBookingPossible: json['privateBookingPossible'] as bool? ?? false,
      tourType: $enumDecodeNullable(_$TourTypeEnumEnumMap, json['tourType']),
      activityLevel: $enumDecodeNullable(
        _$ActivityLevelEnumEnumMap,
        json['activityLevel'],
      ),
      guideLanguages: (json['guideLanguages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      meetingPointDetails: json['meetingPointDetails'] == null
          ? null
          : MeetingPointDetailsModel.fromJson(
              json['meetingPointDetails'] as Map<String, dynamic>,
            ),
      endingPointDetails: json['endingPointDetails'] == null
          ? null
          : MeetingPointDetailsModel.fromJson(
              json['endingPointDetails'] as Map<String, dynamic>,
            ),
      keyInformationSections: (json['keyInformationSections'] as List<dynamic>?)
          ?.map(
            (e) => KeyInformationSectionItemModel.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$TripDetailsModelToJson(TripDetailsModel instance) =>
    <String, dynamic>{
      'eventId': instance.eventId,
      'destinationCity': instance.destinationCity,
      'destinationCountryCode': instance.destinationCountryCode,
      'keyDestinationsSummary': instance.keyDestinationsSummary,
      'itinerarySummaryHtml': instance.itinerarySummaryHtml,
      'transportOverviewShort': instance.transportOverviewShort,
      'accommodationOverviewShort': instance.accommodationOverviewShort,
      'includesTransport': instance.includesTransport,
      'includesAccommodation': instance.includesAccommodation,
      'minAgeRequirement': instance.minAgeRequirement,
      'minGroupSize': instance.minGroupSize,
      'maxGroupSize': instance.maxGroupSize,
      'privateBookingPossible': instance.privateBookingPossible,
      'tourType': _$TourTypeEnumEnumMap[instance.tourType],
      'activityLevel': _$ActivityLevelEnumEnumMap[instance.activityLevel],
      'guideLanguages': instance.guideLanguages,
      'meetingPointDetails': instance.meetingPointDetails,
      'endingPointDetails': instance.endingPointDetails,
      'keyInformationSections': instance.keyInformationSections,
    };

const _$TourTypeEnumEnumMap = {
  TourTypeEnum.guided: 'guided',
  TourTypeEnum.selfGuided: 'selfGuided',
  TourTypeEnum.adventure: 'adventure',
  TourTypeEnum.cultural: 'cultural',
  TourTypeEnum.ecoTour: 'ecoTour',
  TourTypeEnum.sightseeing: 'sightseeing',
  TourTypeEnum.culinary: 'culinary',
  TourTypeEnum.wellness: 'wellness',
  TourTypeEnum.multiDayHike: 'multiDayHike',
  TourTypeEnum.cityBreak: 'cityBreak',
  TourTypeEnum.other: 'other',
};

const _$ActivityLevelEnumEnumMap = {
  ActivityLevelEnum.easy: 'easy',
  ActivityLevelEnum.moderate: 'moderate',
  ActivityLevelEnum.challenging: 'challenging',
  ActivityLevelEnum.strenuous: 'strenuous',
  ActivityLevelEnum.allLevels: 'allLevels',
};
