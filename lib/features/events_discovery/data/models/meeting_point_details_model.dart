import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

/// Represents structured information for a meeting or ending point for a trip,
/// stored in the `meeting_point_details` or `ending_point_details` JSONB fields
/// in the `trip_details` table.
///
/// This model ensures that data like descriptions, addresses, coordinates, times,
/// and instructions are handled in a type-safe manner within the application.
/// For API, AI, MCP Server, and A2A compatibility, the JSON structure should be
/// well-documented, expecting fields like `description` (String, required),
/// `address` (String, optional), `coordinates` (Object with `latitude`, `longitude` numbers, optional),
/// `time` (String, optional, e.g., "08:30"), and `instructions_html` (String, optional).
@immutable
class MeetingPointDetailsModel extends Equatable {
  /// A textual description of the meeting/ending point (e.g., "Main entrance of the Grand Hotel").
  final String description;

  /// The physical address of the point, if applicable.
  final String? address;

  /// Geographical coordinates of the point.
  /// Stored as a map with `latitude` and `longitude` keys.
  final Map<String, double>? coordinates;

  /// The specific time for meeting or ending (e.g., "08:30", "17:00").
  /// The format should be consistent (e.g., HH:mm).
  final String? time;

  /// Detailed instructions, potentially with HTML formatting, for the meeting/ending point.
  /// Consumers should be prepared to sanitize or render this HTML appropriately.
  final String? instructionsHtml;

  /// Creates an instance of [MeetingPointDetailsModel].
  const MeetingPointDetailsModel({
    required this.description,
    this.address,
    this.coordinates,
    this.time,
    this.instructionsHtml,
  });

  /// Creates an instance of [MeetingPointDetailsModel] from a JSON map.
  ///
  /// This factory is used to parse the JSONB object from the database into a typed Dart model.
  /// It includes checks for data types to ensure robustness.
  ///
  /// [json]: A map, typically `Map<String, dynamic>`, representing the
  ///         `meeting_point_details` or `ending_point_details` JSONB object.
  factory MeetingPointDetailsModel.fromJson(Map<String, dynamic> json) {
    Map<String, double>? coords;
    if (json['coordinates'] is Map) {
      final coordsMap = json['coordinates'] as Map;
      // Ensure latitude and longitude are present and are numbers (double or int)
      if (coordsMap.containsKey('latitude') && coordsMap['latitude'] is num &&
          coordsMap.containsKey('longitude') && coordsMap['longitude'] is num) {
        coords = {
          'latitude': (coordsMap['latitude'] as num).toDouble(),
          'longitude': (coordsMap['longitude'] as num).toDouble(),
        };
      }
    }

    return MeetingPointDetailsModel(
      description: json['description'] as String? ?? '',
      address: json['address'] as String?,
      coordinates: coords,
      time: json['time'] as String?,
      instructionsHtml: json['instructions_html'] as String?,
    );
  }

  /// Converts this [MeetingPointDetailsModel] instance to a JSON map.
  ///
  /// Useful for serialization if the model needs to be sent to an API or stored.
  Map<String, dynamic> toJson() {
    return {
      'description': description,
      if (address != null) 'address': address,
      if (coordinates != null) 'coordinates': coordinates,
      if (time != null) 'time': time,
      if (instructionsHtml != null) 'instructions_html': instructionsHtml,
    };
  }

  /// Creates a copy of this [MeetingPointDetailsModel] but with the given fields
  /// replaced with the new values.
  MeetingPointDetailsModel copyWith({
    String? description,
    String? address,
    Map<String, double>? coordinates,
    String? time,
    String? instructionsHtml,
  }) {
    return MeetingPointDetailsModel(
      description: description ?? this.description,
      address: address ?? this.address,
      coordinates: coordinates ?? this.coordinates,
      time: time ?? this.time,
      instructionsHtml: instructionsHtml ?? this.instructionsHtml,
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
} 