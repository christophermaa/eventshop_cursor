import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:eventshop_cursor/shared/models/faq_model.dart'; // Added for FaqModel type

/// {@template event_model}
/// Represents a single event from the database.
///
/// This model only includes fields from the `events` table and denormalized
/// organization/category fields for display. Related data (itinerary, trip details, FAQ)
/// are handled by separate models and BLoCs.
/// {@endtemplate}
@immutable
class EventModel extends Equatable {
  /// The type of the event (e.g., 'trip', 'concert', etc.)
  final String eventType;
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
  final Map<String, dynamic>? locationCoordinates;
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
  /// A list of frequently asked questions for the event.
  final List<FaqModel>? faqs;

  /// Creates an [EventModel].
  const EventModel({
    required this.eventType,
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
    this.faqs,
  });

  /// Creates an [EventModel] from a JSON map.
  /// Creates an [EventModel] from a JSON map.
  /// Throws [ArgumentError] if event_type is missing or null.
  factory EventModel.fromJson(Map<String, dynamic> json) {
    final eventType = json['event_type'];
    if (eventType == null) {
      throw ArgumentError('event_type is required in EventModel JSON');
    }
    return EventModel(
      eventType: eventType as String,
      id: json['id'] as String,
      organizationId: json['organization_id'] as String,
      organizationName: json['organization_name'] as String?,
      organizationLogoUrl: json['organization_logo_url'] as String?,
      createdByProfileId: json['created_by_profile_id'] as String,
      title: json['title'] ?? '',
      slug: json['slug'] as String,
      descriptionHtml: json['description_html'],
      shortSummary: json['short_summary'],
      primaryCategoryId: json['primary_category_id'] as String?,
      primaryCategoryName: json['primary_category_name'] as String?,
      secondaryCategoryNames: (json['secondary_category_names'] as List?)?.cast<String>() ?? [],
      secondaryCategoryIds: (json['secondary_category_ids'] as List?)?.cast<String>() ?? [],
      status: json['status'] ?? '',
      startDatetime: DateTime.parse(json['start_datetime']),
      endDatetime: DateTime.parse(json['end_datetime']),
      timezone: json['timezone'] ?? '',
      isOnlineEvent: json['is_online_event'] ?? false,
      onlineEventUrl: json['online_event_url'],
      locationName: json['location_name'],
      locationAddressStreet: json['location_address_street'],
      locationAddressCity: json['location_address_city'],
      locationAddressPostalCode: json['location_address_postal_code'],
      locationAddressCountryCode: json['location_address_country_code'],
      locationCoordinates: json['location_coordinates'] as Map<String, dynamic>?,
      mainImageUrl: json['main_image_url'],
      videoUrl: json['video_url'],
      capacity: json['capacity'] as int?,
      isFree: json['is_free'] ?? false,
      lowestTicketPriceCents: json['lowest_ticket_price_cents'] as int?,
      visibility: json['visibility'] ?? 'public',
      publishedAt: json['published_at'] != null ? DateTime.parse(json['published_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      faqs: (json['faqs'] as List<dynamic>?)
          ?.map((faqJson) => FaqModel.fromMap(faqJson as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'event_type': eventType,
      'id': id,
      'organization_id': organizationId,
      'organization_name': organizationName,
      'organization_logo_url': organizationLogoUrl,
      'created_by_profile_id': createdByProfileId,
      'title': title,
      'slug': slug,
      'description_html': descriptionHtml,
      'short_summary': shortSummary,
      'primary_category_id': primaryCategoryId,
      'primary_category_name': primaryCategoryName,
      'secondary_category_names': secondaryCategoryNames,
      'secondary_category_ids': secondaryCategoryIds,
      'status': status,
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
      'location_coordinates': locationCoordinates,
      'main_image_url': mainImageUrl,
      'video_url': videoUrl,
      'capacity': capacity,
      'is_free': isFree,
      'lowest_ticket_price_cents': lowestTicketPriceCents,
      'visibility': visibility,
      'published_at': publishedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'faqs': faqs?.map((e) => e.toMap()).toList(),
    };
  }

  /// Returns a copy of this EventModel with updated fields.
  /// 
  /// The [eventType] field is required and cannot be null.
  EventModel copyWith({
    required String eventType,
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
    List<FaqModel>? faqs,
  }) {
    return EventModel(
      eventType: eventType ?? this.eventType,
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      organizationName: organizationName ?? this.organizationName,
      organizationLogoUrl: organizationLogoUrl ?? this.organizationLogoUrl,
      createdByProfileId: createdByProfileId ?? this.createdByProfileId,
      title: title ?? this.title,
      slug: slug ?? this.slug,
      descriptionHtml: descriptionHtml ?? this.descriptionHtml,
      shortSummary: shortSummary ?? this.shortSummary,
      primaryCategoryId: primaryCategoryId ?? this.primaryCategoryId,
      primaryCategoryName: primaryCategoryName ?? this.primaryCategoryName,
      secondaryCategoryNames: secondaryCategoryNames ?? this.secondaryCategoryNames,
      secondaryCategoryIds: secondaryCategoryIds ?? this.secondaryCategoryIds,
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
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      faqs: faqs ?? this.faqs,
    );
  }

  @override
  List<Object?> get props => [
        eventType,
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
        faqs,
      ];

  @override
  String toString() => 'EventModel(id: $id, title: $title)';
}
