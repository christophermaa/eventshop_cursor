import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'meeting_point_details_model.g.dart';

/// {@template meeting_point_details_model}
/// Represents the structured data for `meeting_point_details` or
/// `ending_point_details` JSONB fields in the `trip_details` table.
///
/// This model holds information about where and when a trip or event segment
/// starts or ends, including address, coordinates, time, and instructions.
/// {@endtemplate}
@immutable
@JsonSerializable()
class MeetingPointDetailsModel extends Equatable {
  /// A textual description of the meeting point (e.g., "Main entrance of the Grand Hotel").
  final String description;

  /// The street address of the meeting point, if applicable.
  final String? address;

  /// Geographic coordinates (latitude and longitude) of the meeting point.
  /// The map should store keys 'latitude' and 'longitude' with double values.
  final Map<String, double>? coordinates;

  /// The specific time for meeting (e.g., "08:30").
  final String? time;

  /// Detailed instructions for finding the meeting point or what to do upon arrival,
  /// potentially containing HTML for formatting.
  final String? instructionsHtml;

  /// {@macro meeting_point_details_model}
  const MeetingPointDetailsModel({
    required this.description,
    this.address,
    this.coordinates,
    this.time,
    this.instructionsHtml,
  });

  factory MeetingPointDetailsModel.fromJson(Map<String, dynamic> json) => _$MeetingPointDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$MeetingPointDetailsModelToJson(this);

  /// Creates a copy of this [MeetingPointDetailsModel] but with the given fields
  /// replaced with the new values.
  MeetingPointDetailsModel copyWith({
    String? description,
    String? address,
    Map<String, double>? coordinates,
    String? time,
    String? instructionsHtml,
    bool allowNullAddress = false,
    bool allowNullCoordinates = false,
    bool allowNullTime = false,
    bool allowNullInstructionsHtml = false,
  }) {
    return MeetingPointDetailsModel(
      description: description ?? this.description,
      address: allowNullAddress ? address : address ?? this.address,
      coordinates: allowNullCoordinates ? coordinates : coordinates ?? this.coordinates,
      time: allowNullTime ? time : time ?? this.time,
      instructionsHtml: allowNullInstructionsHtml ? instructionsHtml : instructionsHtml ?? this.instructionsHtml,
    );
  }

  @override
  List<Object?> get props => [
        description,
        address,
        coordinates,
        time,
        instructionsHtml,
      ];

  @override
  String toString() {
    return 'MeetingPointDetailsModel(description: $description, address: $address, coordinates: $coordinates, time: $time, instructionsHtml: $instructionsHtml)';
  }
} 