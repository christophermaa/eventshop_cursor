import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:eventshop_cursor/features/event_details/data/models/trip_enums.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart'; // For KeyInformationSectionModel

part 'trip_details_model.g.dart';

@JsonSerializable(explicitToJson: true, createToJson: true, fieldRename: FieldRename.snake)
class PointDetailsModel extends Equatable {
  final String? time;
  final String? address;
  final String? description;
  final String? instructionsHtml;
  // final Map<String, dynamic>? coordinates; // Example: { "latitude": 60.123, "longitude": 24.456 }

  const PointDetailsModel({
    this.time,
    this.address,
    this.description,
    this.instructionsHtml,
    // this.coordinates,
  });

  factory PointDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$PointDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$PointDetailsModelToJson(this);

  @override
  List<Object?> get props => [time, address, description, instructionsHtml];
}


// Helper functions for enum serialization/deserialization
TourType _tourTypeFromJson(String? jsonValue) => TourType.fromString(jsonValue);
String _tourTypeToJson(TourType tourType) => tourType.toJson();

ActivityLevel _activityLevelFromJson(String? jsonValue) => ActivityLevel.fromString(jsonValue);
String _activityLevelToJson(ActivityLevel activityLevel) => activityLevel.toJson();

@JsonSerializable(
  explicitToJson: true, 
  createToJson: true, 
  fieldRename: FieldRename.snake
)
class TripDetailsModel extends Equatable {
  final String eventId;
  final DateTime? updatedAt; // Standard field, keep

  // Fields from the provided DB schema
  final String? destinationCity;
  final String? destinationCountryCode;
  final String? itinerarySummaryHtml;
  final bool includesTransport;
  final bool includesAccommodation;
  final int? minAgeRequirement;
  final List<String>? keyDestinationsSummary;
  final String? transportOverviewShort;
  final String? accommodationOverviewShort;
  final int? minGroupSize;
  final int? maxGroupSize;
  final bool privateBookingPossible;
  
  @JsonKey(fromJson: _tourTypeFromJson, toJson: _tourTypeToJson)
  final TourType tourType; // From DB: tour_type
  
  @JsonKey(fromJson: _activityLevelFromJson, toJson: _activityLevelToJson)
  final ActivityLevel activityLevel; // From DB: activity_level
  
  final List<String>? guideLanguages;
  final PointDetailsModel? meetingPointDetails;
  final PointDetailsModel? endingPointDetails;
  final List<KeyInformationSectionModel>? keyInformationSections; // jsonb

  const TripDetailsModel({
    required this.eventId,
    this.updatedAt,
    this.destinationCity,
    this.destinationCountryCode,
    this.itinerarySummaryHtml,
    this.includesTransport = false, // Default from DB
    this.includesAccommodation = false, // Default from DB
    this.minAgeRequirement,
    this.keyDestinationsSummary,
    this.transportOverviewShort,
    this.accommodationOverviewShort,
    this.minGroupSize,
    this.maxGroupSize,
    this.privateBookingPossible = false, // Default from DB
    this.tourType = TourType.unknown, // Default if not in JSON
    this.activityLevel = ActivityLevel.unknown, // Default if not in JSON
    this.guideLanguages,
    this.meetingPointDetails,
    this.endingPointDetails,
    this.keyInformationSections,
  });

  factory TripDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$TripDetailsModelFromJson(json);

  Map<String, dynamic> toJson() => _$TripDetailsModelToJson(this);

  @override
  List<Object?> get props => [
        eventId,
        updatedAt,
        destinationCity,
        destinationCountryCode,
        itinerarySummaryHtml,
        includesTransport,
        includesAccommodation,
        minAgeRequirement,
        keyDestinationsSummary,
        transportOverviewShort,
        accommodationOverviewShort,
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
