import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

import '../../../../core/models/enums.dart';
import 'trip_details_model.dart';

/// Represents a core event entity, corresponding to the `events` table in the database.
///
/// This model includes common event information and can optionally hold detailed
/// trip-specific information via the [tripDetails] field if the event is a trip.
/// It is designed to be versatile for displaying event cards, lists, and full details.
///
/// For API, AI, MCP Server, and A2A compatibility:
/// - ENUM fields (`status`, `visibility`) are mapped to Dart ENUMs for structured data.
/// - The `tripDetails` field, if present, provides rich, structured trip information
///   (see [TripDetailsModel] for its API considerations).
/// - Date and time fields should be consistently handled, preferably in UTC for storage
///   and converted to local timezones in the UI layer, considering the `timezone` field.
/// - Nullable fields should be clearly documented in any API exposing this model.
@immutable
class EventModel extends Equatable {
  /// The unique identifier for the event.
  final String id;

  /// The ID of the organization that created this event.
  final String organizationId;

  /// The name of the organization (denormalized or joined).
  final String? organizationName; // Assuming this will be joined

  /// The ID of the user profile that created this event.
  final String createdByProfileId;

  /// The title of the event.
  final String title;

  /// A URL-friendly slug for the event.
  final String? slug;

  /// A detailed description of the event, potentially containing HTML.
  /// Consumers should be prepared to sanitize or render HTML appropriately.
  final String? descriptionHtml;

  /// A short summary of the event.
  final String? shortSummary;

  /// The ID of the primary category this event belongs to.
  final String? primaryCategoryId;

  /// The name of the primary category (denormalized or joined).
  final String? primaryCategoryName; // Assuming this will be joined

  /// The current status of the event (e.g., draft, published, canceled).
  /// Maps to the `entity_status` PostgreSQL ENUM.
  final EntityStatus? status;

  /// The start date and time of the event.
  /// It's recommended to handle this as UTC and use [timezone] for display.
  final DateTime startDatetime;

  /// The end date and time of the event.
  /// It's recommended to handle this as UTC and use [timezone] for display.
  final DateTime endDatetime;

  /// The IANA timezone string for the event's local time (e.g., "Europe/Helsinki").
  final String timezone;

  /// Indicates if the event is an online event.
  final bool isOnlineEvent;

  /// The URL for attending the online event, if applicable.
  final String? onlineEventUrl;

  /// The name of the event's location (e.g., "Convention Center Hall A").
  final String? locationName;

  /// The street address of the event's location.
  final String? locationAddressStreet;

  /// The city of the event's location.
  final String? locationAddressCity;

  /// The postal code of the event's location.
  final String? locationAddressPostalCode;

  /// The country code of the event's location (e.g., "FI", "SE").
  final String? locationAddressCountryCode;

  /// Geographical coordinates of the event's location (latitude, longitude).
  /// Stored as `geography(POINT, 4326)` in the database.
  /// Represented here as a map for simplicity in `fromJson` if coming from PostgREST.
  /// Consider using a dedicated GeoPoint model if more complex geo operations are needed.
  final Map<String, double>? locationCoordinates; // Example: { 'latitude': 60.1699, 'longitude': 24.9384 }

  /// URL to the main image for the event.
  final String? mainImageUrl;

  /// URL to a promotional video for the event, if any.
  final String? videoUrl;

  /// The total capacity for the event, if applicable.
  final int? capacity;

  /// Indicates if the event is free.
  /// Denormalized from products on the `events` table.
  final bool isFree;

  /// The lowest price for a ticket to this event, in cents.
  /// Denormalized from products on the `events` table.
  final int? lowestTicketPriceCents;

  /// The visibility status of the event (e.g., public, unlisted).
  /// Maps to the `visibility_enum` PostgreSQL ENUM.
  final VisibilityType? visibility;

  /// The date and time when the event was published.
  final DateTime? publishedAt;

  /// Detailed information specific to trips, if this event is a trip.
  /// This will be null if the event is not a trip.
  final TripDetailsModel? tripDetails;

  /// Timestamp of when the event record was created.
  final DateTime createdAt;

  /// Timestamp of when the event record was last updated.
  final DateTime updatedAt;

  /// List of names of other categories this event is associated with (excluding the primary one).
  final List<String> secondaryCategoryNames;

  /// Creates an instance of [EventModel].
  const EventModel({
    required this.id,
    required this.organizationId,
    this.organizationName,
    required this.createdByProfileId,
    required this.title,
    this.slug,
    this.descriptionHtml,
    this.shortSummary,
    this.primaryCategoryId,
    this.primaryCategoryName,
    this.status,
    required this.startDatetime,
    required this.endDatetime,
    required this.timezone,
    required this.isOnlineEvent,
    this.onlineEventUrl,
    this.locationName,
    this.locationAddressStreet,
    this.locationAddressCity,
    this.locationAddressPostalCode,
    this.locationAddressCountryCode,
    this.locationCoordinates,
    this.mainImageUrl,
    this.videoUrl,
    this.capacity,
    required this.isFree,
    this.lowestTicketPriceCents,
    this.visibility,
    this.publishedAt,
    this.tripDetails, // Nullable, only present for trip-type events
    required this.createdAt,
    required this.updatedAt,
    this.secondaryCategoryNames = const [], // Initialize with empty list
  });

  /// Helper getter to determine if this event is a trip based on the presence of [tripDetails].
  bool get isTrip => tripDetails != null;

  /// Creates an instance of [EventModel] from a JSON map.
  ///
  /// This factory is crucial for parsing event data from Supabase or other JSON sources.
  /// It handles the conversion of string ENUMs to Dart ENUMs, date strings to [DateTime],
  /// and conditionally parses nested `trip_details` if present.
  ///
  /// [json]: A map, typically `Map<String, dynamic>`, representing an event.
  factory EventModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse GeoJSON point coordinates if present
    Map<String, double>? parseCoordinates(dynamic coords) {
      if (coords is Map && 
          coords.containsKey('coordinates') && 
          coords['coordinates'] is List && 
          (coords['coordinates'] as List).length == 2) {
        final List<dynamic> lonLat = coords['coordinates'];
        if (lonLat[0] is num && lonLat[1] is num) {
           return {'longitude': (lonLat[0] as num).toDouble(), 'latitude': (lonLat[1] as num).toDouble()};
        }
      }
      return null;
    }

    return EventModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      organizationName: json['organization'] != null && json['organization'] is Map
          ? (json['organization'] as Map<String, dynamic>)['organization_name'] as String?
          : json['organization_name'] as String?, // Fallback for old structure or direct field
      createdByProfileId: json['created_by_profile_id'] as String,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String?,
      descriptionHtml: json['description_html'] as String?,
      shortSummary: json['short_summary'] as String?,
      primaryCategoryId: json['primary_category_id'] as String?,
      primaryCategoryName: json['primary_category'] != null && json['primary_category'] is Map
          ? (json['primary_category'] as Map<String, dynamic>)['primary_category_name'] as String?
          : json['primary_category_name'] as String?, // Fallback for direct field
      secondaryCategoryNames: json['secondary_categories'] is List
          ? (json['secondary_categories'] as List<dynamic>)
              .map((category) {
                final categoryMap = category as Map<String, dynamic>;
                return categoryMap['name'] as String? ?? ''; // Provide default for null names
              })
              .where((name) => name.isNotEmpty) // Filter out any empty names resulting from nulls
              .toList()
          : const [],
      status: EntityStatus.fromString(json['status'] as String?),
      startDatetime: DateTime.parse(json['start_datetime'] as String),
      endDatetime: DateTime.parse(json['end_datetime'] as String),
      timezone: json['timezone'] as String? ?? 'UTC',
      isOnlineEvent: json['is_online_event'] as bool? ?? false,
      onlineEventUrl: json['online_event_url'] as String?,
      locationName: json['location_name'] as String?,
      locationAddressStreet: json['location_address_street'] as String?,
      locationAddressCity: json['location_address_city'] as String?,
      locationAddressPostalCode: json['location_address_postal_code'] as String?,
      locationAddressCountryCode: json['location_address_country_code'] as String?,
      locationCoordinates: parseCoordinates(json['location_coordinates']),
      mainImageUrl: json['main_image_url'] as String?,
      videoUrl: json['video_url'] as String?,
      capacity: json['capacity'] as int?,
      isFree: json['is_free'] as bool? ?? false,
      lowestTicketPriceCents: json['lowest_ticket_price_cents'] as int?,
      visibility: VisibilityType.fromString(json['visibility'] as String?),
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'] as String)
          : null,
      tripDetails: json['trip_details'] != null && (json['trip_details'] is Map && (json['trip_details'] as Map).isNotEmpty) 
          ? TripDetailsModel.fromJson(json['trip_details'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Converts this [EventModel] instance to a JSON map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'organization_id': organizationId,
      'organization_name': organizationName,
      'created_by_profile_id': createdByProfileId,
      'title': title,
      'slug': slug,
      'description_html': descriptionHtml,
      'short_summary': shortSummary,
      'primary_category_id': primaryCategoryId,
      'primary_category_name': primaryCategoryName,
      'secondaryCategoryNames': secondaryCategoryNames,
      'status': status?.toJson(),
      'start_datetime': startDatetime.toIso8601String(),
      'end_datetime': endDatetime.toIso8601String(),
      'timezone': timezone,
      'is_online_event': isOnlineEvent,
      'online_event_url': onlineEventUrl,
      'location_name': locationName,
      'location_address_street': locationAddressStreet,
      'location_address_city': locationAddressCity,
      'location_address_postal_code': locationAddressPostalCode,
      'location_address_country_code': locationAddressCountryCode,
      // For PostGIS geography point, format as GeoJSON Point string or specific object PostgREST expects
      'location_coordinates': locationCoordinates != null 
          ? {
              'type': 'Point',
              'coordinates': [locationCoordinates!['longitude'], locationCoordinates!['latitude']]
            } 
          : null,
      'main_image_url': mainImageUrl,
      'video_url': videoUrl,
      'capacity': capacity,
      'is_free': isFree,
      'lowest_ticket_price_cents': lowestTicketPriceCents,
      'visibility': visibility?.toJson(),
      'published_at': publishedAt?.toIso8601String(),
      'trip_details': tripDetails?.toJson(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Creates a copy of this [EventModel] but with the given fields replaced.
  EventModel copyWith({
    String? id,
    String? organizationId,
    String? organizationName,
    String? createdByProfileId,
    String? title,
    String? slug,
    String? descriptionHtml,
    String? shortSummary,
    String? primaryCategoryId,
    String? primaryCategoryName,
    EntityStatus? status,
    DateTime? startDatetime,
    DateTime? endDatetime,
    String? timezone,
    bool? isOnlineEvent,
    String? onlineEventUrl,
    String? locationName,
    String? locationAddressStreet,
    String? locationAddressCity,
    String? locationAddressPostalCode,
    String? locationAddressCountryCode,
    Map<String, double>? locationCoordinates,
    String? mainImageUrl,
    String? videoUrl,
    int? capacity,
    bool? isFree,
    int? lowestTicketPriceCents,
    VisibilityType? visibility,
    DateTime? publishedAt,
    TripDetailsModel? tripDetails,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? secondaryCategoryNames,
  }) {
    return EventModel(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      createdByProfileId: createdByProfileId ?? this.createdByProfileId,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      descriptionHtml: descriptionHtml ?? this.descriptionHtml,
      shortSummary: shortSummary ?? this.shortSummary,
      primaryCategoryId: primaryCategoryId ?? this.primaryCategoryId,
      primaryCategoryName: primaryCategoryName ?? this.primaryCategoryName,
      status: status ?? this.status,
      startDatetime: startDatetime ?? this.startDatetime,
      endDatetime: endDatetime ?? this.endDatetime,
      timezone: timezone ?? this.timezone,
      isOnlineEvent: isOnlineEvent ?? this.isOnlineEvent,
      onlineEventUrl: onlineEventUrl ?? this.onlineEventUrl,
      locationName: locationName ?? this.locationName,
      locationAddressStreet: locationAddressStreet ?? this.locationAddressStreet,
      locationAddressCity: locationAddressCity ?? this.locationAddressCity,
      locationAddressPostalCode: locationAddressPostalCode ?? this.locationAddressPostalCode,
      locationAddressCountryCode: locationAddressCountryCode ?? this.locationAddressCountryCode,
      locationCoordinates: locationCoordinates ?? this.locationCoordinates,
      mainImageUrl: mainImageUrl ?? this.mainImageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      capacity: capacity ?? this.capacity,
      isFree: isFree ?? this.isFree,
      lowestTicketPriceCents: lowestTicketPriceCents ?? this.lowestTicketPriceCents,
      visibility: visibility ?? this.visibility,
      publishedAt: publishedAt ?? this.publishedAt,
      tripDetails: tripDetails ?? this.tripDetails, // Standard pattern for nullable field update
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      secondaryCategoryNames: secondaryCategoryNames ?? this.secondaryCategoryNames,
    );
  }

  @override
  List<Object?> get props => [
        id,
        organizationId,
        organizationName,
        createdByProfileId,
        title,
        slug,
        descriptionHtml,
        shortSummary,
        primaryCategoryId,
        primaryCategoryName,
        secondaryCategoryNames,
        status,
        startDatetime,
        endDatetime,
        timezone,
        isOnlineEvent,
        onlineEventUrl,
        locationName,
        locationAddressStreet,
        locationAddressCity,
        locationAddressPostalCode,
        locationAddressCountryCode,
        locationCoordinates,
        mainImageUrl,
        videoUrl,
        capacity,
        isFree,
        lowestTicketPriceCents,
        visibility,
        publishedAt,
        tripDetails,
        createdAt,
        updatedAt,
      ];
} 