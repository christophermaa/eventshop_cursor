import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart'; // Updated to shared

/// {@template event_model}
/// Represents an event or trip, serving as the primary data model for event listings
/// and detail displays.
///
/// This model includes common event properties and can nest a [TripDetailsModel]
/// for events that are specifically trips, providing richer, trip-specific information.
/// It also includes denormalized organization and category names for display purposes.
/// {@endtemplate}
@immutable
class EventModel extends Equatable {
  /// The unique identifier for the event.
  final String id;

  /// The ID of the organization hosting the event.
  final String organizationId;

  /// The name of the organization, denormalized for display.
  final String? organizationName; 

  /// The URL of the organization's logo, denormalized for display.
  final String? organizationLogoUrl;

  /// The ID of the user who created the event.
  final String createdByProfileId;

  /// The main title of the event.
  final String title;

  /// A URL-friendly slug for the event.
  final String slug;

  /// A detailed description of the event, potentially containing HTML.
  final String? descriptionHtml;

  /// A short summary of the event.
  final String? shortSummary;

  /// The ID of the event's primary category.
  final String? primaryCategoryId;

  /// The name of the event's primary category, denormalized for display.
  final String? primaryCategoryName;

  /// A list of names for secondary categories the event belongs to.
  final List<String> secondaryCategoryNames;

  /// A list of IDs for secondary categories the event belongs to.
  final List<String> secondaryCategoryIds;

  /// The current status of the event (e.g., 'draft', 'published', 'canceled').
  /// Should map to an ENUM like `entity_status` from the database schema.
  final String status;

  /// The starting date and time of the event.
  final DateTime startDatetime;

  /// The ending date and time of the event.
  final DateTime endDatetime;

  /// The timezone in which the event takes place (e.g., 'Europe/Helsinki').
  final String timezone;

  /// Indicates if the event is an online event.
  final bool isOnlineEvent;

  /// The URL for accessing the online event, if applicable.
  final String? onlineEventUrl;

  /// The name of the event's physical location (e.g., venue name).
  final String? locationName;

  /// The street address of the event's location.
  final String? locationAddressStreet;

  /// The city of the event's location.
  final String? locationAddressCity;

  /// The postal code of the event's location.
  final String? locationAddressPostalCode;

  /// The ISO country code of the event's location.
  final String? locationAddressCountryCode;

  /// Geographic coordinates (latitude and longitude) of the event's location.
  /// Expected to be a PostGIS geography point, handled as Map<String, double> in Dart.
  final Map<String, dynamic>? locationCoordinates; // Could be a dedicated LatLng model too

  /// The URL of the event's main display image.
  final String? mainImageUrl;

  /// The URL of a promotional video for the event, if any.
  final String? videoUrl;

  /// The maximum participant capacity for the event.
  final int? capacity;

  /// Indicates if the event is free of charge.
  final bool isFree;

  /// The lowest price for a ticket to the event, in cents.
  final int? lowestTicketPriceCents;

  /// The visibility setting for the event (e.g., 'public', 'unlisted').
  /// Should map to an ENUM like `visibility_enum`.
  final String visibility;

  /// The date and time when the event was published.
  final DateTime? publishedAt;

  /// The date and time when the event record was created.
  final DateTime createdAt;

  /// The date and time when the event record was last updated.
  final DateTime updatedAt;

  /// Detailed information if the event is a trip. Null otherwise.
  final TripDetailsModel? tripDetails;

  /// Helper getter to quickly check if this event has trip details.
  bool get isTrip => tripDetails != null;

  /// {@macro event_model}
  const EventModel({
    required this.id,
    required this.organizationId,
    this.organizationName,
    this.organizationLogoUrl,
    required this.createdByProfileId,
    required this.title,
    required this.slug,
    this.descriptionHtml,
    this.shortSummary,
    this.primaryCategoryId,
    this.primaryCategoryName,
    this.secondaryCategoryNames = const [],
    this.secondaryCategoryIds = const [],
    required this.status,
    required this.startDatetime,
    required this.endDatetime,
    required this.timezone,
    this.isOnlineEvent = false,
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
    this.isFree = false,
    this.lowestTicketPriceCents,
    required this.visibility,
    this.publishedAt,
    required this.createdAt,
    required this.updatedAt,
    this.tripDetails,
  });

  /// Creates an [EventModel] from a JSON map.
  factory EventModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse category data which might come directly or nested
    Map<String, dynamic>? getCategoryData(dynamic categoryField) {
      if (categoryField is Map<String, dynamic>) {
        return categoryField;
      }
      return null;
    }

    // Extract primary category details
    final primaryCatData = getCategoryData(json['categories']);
    
    // Extract secondary categories (both names and IDs)
    final List<String> secCategoryNames = [];
    final List<String> secCategoryIds = [];
    final eventCategoriesList = json['event_categories'] as List<dynamic>?;
    if (eventCategoriesList != null) {
      for (final item in eventCategoriesList) {
        if (item is Map<String, dynamic>) {
          final categoryData = getCategoryData(item['categories']);
          if (categoryData != null) {
            if (categoryData['name'] is String) {
              secCategoryNames.add(categoryData['name'] as String);
            }
            if (categoryData['id'] is String) {
              secCategoryIds.add(categoryData['id'] as String);
            }
          }
        }
      }
    }

    return EventModel(
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      organizationName: (json['organizations'] as Map<String, dynamic>?)?['name'] as String?,
      organizationLogoUrl: (json['organizations'] as Map<String, dynamic>?)?['logo_url'] as String?,
      createdByProfileId: json['created_by_profile_id'] as String,
      title: json['title'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      descriptionHtml: json['description_html'] as String?,
      shortSummary: json['short_summary'] as String?,
      primaryCategoryId: json['primary_category_id'] as String?,
      primaryCategoryName: primaryCatData?['name'] as String?,
      secondaryCategoryNames: secCategoryNames,
      secondaryCategoryIds: secCategoryIds,
      status: json['status'] as String? ?? 'draft',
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
      locationCoordinates: json['location_coordinates'] != null && json['location_coordinates'] is Map<String,dynamic>
          ? json['location_coordinates'] as Map<String, dynamic> 
          : null, 
      mainImageUrl: json['main_image_url'] as String?,
      videoUrl: json['video_url'] as String?,
      capacity: json['capacity'] as int?,
      isFree: json['is_free'] as bool? ?? false,
      lowestTicketPriceCents: json['lowest_ticket_price_cents'] as int?,
      visibility: json['visibility'] as String? ?? 'public',
      publishedAt: json['published_at'] != null
          ? DateTime.parse(json['published_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      tripDetails: json['trip_details'] != null && 
                     (json['trip_details'] is List && (json['trip_details'] as List).isNotEmpty) && 
                     (json['trip_details'] as List).first is Map<String, dynamic>
          ? TripDetailsModel.fromJson((json['trip_details'] as List<dynamic>).first as Map<String, dynamic>)
          : json['trip_details'] is Map<String, dynamic> // Handle direct object if not a list (e.g. from RPC)
              ? TripDetailsModel.fromJson(json['trip_details'] as Map<String, dynamic>)
              : null,
    );
  }

  /// Creates a copy of this [EventModel] but with the given fields
  /// replaced with the new values.
  EventModel copyWith({
    String? id,
    String? organizationId,
    String? organizationName,
    String? organizationLogoUrl,
    String? createdByProfileId,
    String? title,
    String? slug,
    String? descriptionHtml,
    String? shortSummary,
    String? primaryCategoryId,
    String? primaryCategoryName,
    List<String>? secondaryCategoryNames,
    List<String>? secondaryCategoryIds,
    String? status,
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
    Map<String, dynamic>? locationCoordinates,
    String? mainImageUrl,
    String? videoUrl,
    int? capacity,
    bool? isFree,
    int? lowestTicketPriceCents,
    String? visibility,
    DateTime? publishedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    TripDetailsModel? tripDetails,
    bool allowNullOrganizationName = false,
    bool allowNullOrganizationLogoUrl = false,
    bool allowNullDescriptionHtml = false,
    bool allowNullShortSummary = false,
    bool allowNullPrimaryCategoryId = false,
    bool allowNullPrimaryCategoryName = false,
    bool allowNullOnlineEventUrl = false,
    bool allowNullLocationName = false,
    bool allowNullLocationAddressStreet = false,
    bool allowNullLocationAddressCity = false,
    bool allowNullLocationAddressPostalCode = false,
    bool allowNullLocationAddressCountryCode = false,
    bool allowNullLocationCoordinates = false,
    bool allowNullMainImageUrl = false,
    bool allowNullVideoUrl = false,
    bool allowNullCapacity = false,
    bool allowNullLowestTicketPriceCents = false,
    bool allowNullPublishedAt = false,
    bool allowNullTripDetails = false,
  }) {
    return EventModel(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationName: allowNullOrganizationName ? organizationName : organizationName ?? this.organizationName,
      organizationLogoUrl: allowNullOrganizationLogoUrl ? organizationLogoUrl : organizationLogoUrl ?? this.organizationLogoUrl,
      createdByProfileId: createdByProfileId ?? this.createdByProfileId,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      descriptionHtml: allowNullDescriptionHtml ? descriptionHtml : descriptionHtml ?? this.descriptionHtml,
      shortSummary: allowNullShortSummary ? shortSummary : shortSummary ?? this.shortSummary,
      primaryCategoryId: allowNullPrimaryCategoryId ? primaryCategoryId : primaryCategoryId ?? this.primaryCategoryId,
      primaryCategoryName: allowNullPrimaryCategoryName ? primaryCategoryName : primaryCategoryName ?? this.primaryCategoryName,
      secondaryCategoryNames: secondaryCategoryNames ?? this.secondaryCategoryNames,
      secondaryCategoryIds: secondaryCategoryIds ?? this.secondaryCategoryIds,
      status: status ?? this.status,
      startDatetime: startDatetime ?? this.startDatetime,
      endDatetime: endDatetime ?? this.endDatetime,
      timezone: timezone ?? this.timezone,
      isOnlineEvent: isOnlineEvent ?? this.isOnlineEvent,
      onlineEventUrl: allowNullOnlineEventUrl ? onlineEventUrl : onlineEventUrl ?? this.onlineEventUrl,
      locationName: allowNullLocationName ? locationName : locationName ?? this.locationName,
      locationAddressStreet: allowNullLocationAddressStreet ? locationAddressStreet : locationAddressStreet ?? this.locationAddressStreet,
      locationAddressCity: allowNullLocationAddressCity ? locationAddressCity : locationAddressCity ?? this.locationAddressCity,
      locationAddressPostalCode: allowNullLocationAddressPostalCode ? locationAddressPostalCode : locationAddressPostalCode ?? this.locationAddressPostalCode,
      locationAddressCountryCode: allowNullLocationAddressCountryCode ? locationAddressCountryCode : locationAddressCountryCode ?? this.locationAddressCountryCode,
      locationCoordinates: allowNullLocationCoordinates ? locationCoordinates : locationCoordinates ?? this.locationCoordinates,
      mainImageUrl: allowNullMainImageUrl ? mainImageUrl : mainImageUrl ?? this.mainImageUrl,
      videoUrl: allowNullVideoUrl ? videoUrl : videoUrl ?? this.videoUrl,
      capacity: allowNullCapacity ? capacity : capacity ?? this.capacity,
      isFree: isFree ?? this.isFree,
      lowestTicketPriceCents: allowNullLowestTicketPriceCents ? lowestTicketPriceCents : lowestTicketPriceCents ?? this.lowestTicketPriceCents,
      visibility: visibility ?? this.visibility,
      publishedAt: allowNullPublishedAt ? publishedAt : publishedAt ?? this.publishedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tripDetails: allowNullTripDetails ? tripDetails : tripDetails ?? this.tripDetails,
    );
  }

  @override
  List<Object?> get props => [
        id,
        organizationId,
        organizationName,
        organizationLogoUrl,
        createdByProfileId,
        title,
        slug,
        descriptionHtml,
        shortSummary,
        primaryCategoryId,
        primaryCategoryName,
        secondaryCategoryNames,
        secondaryCategoryIds,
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
        createdAt,
        updatedAt,
        tripDetails,
      ];

  @override
  String toString() {
    return 'EventModel(id: $id, title: $title)'; // Truncated for brevity
  }
} 