/// Data models for the Event Details feature.
///
/// These models represent the data structures fetched from the backend
/// for displaying detailed information about a specific event or trip.

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart';

// We might need models from shared/models later, but for now,
// let's focus on the data directly related to event details as per schema.

part 'event_detail_models.g.dart';

/// Represents the detailed information for an event, potentially including
/// trip-specific details and itinerary.
@JsonSerializable()
class FullEventDetailModel extends Equatable {
  const FullEventDetailModel({
    @JsonKey(name: 'id') this.id, // nullable for debugging
    @JsonKey(name: 'organization_id') this.organizationId, // Mapped from snake_case
    @JsonKey(name: 'created_by_profile_id') this.createdByProfileId, // Mapped from snake_case
    @JsonKey(name: 'title') this.title, // nullable for debugging
    @JsonKey(name: 'slug') this.slug, // nullable for debugging
    @JsonKey(name: 'description_html') this.descriptionHtml, // Mapped from snake_case
    @JsonKey(name: 'short_summary') this.shortSummary, // Mapped from snake_case
    @JsonKey(name: 'primary_category_id') this.primaryCategoryId, // Mapped from snake_case
    @JsonKey(name: 'status') this.status, // nullable for debugging
    @JsonKey(name: 'start_datetime') this.startDatetime, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'end_datetime') this.endDatetime, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'timezone') this.timezone, // nullable for debugging
    @JsonKey(name: 'is_online_event') this.isOnlineEvent, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'online_event_url') this.onlineEventUrl, // Mapped from snake_case
    @JsonKey(name: 'location_name') this.locationName, // Mapped from snake_case
    @JsonKey(name: 'location_address_street') this.locationAddressStreet, // Mapped from snake_case
    @JsonKey(name: 'location_address_city') this.locationAddressCity, // Mapped from snake_case
    @JsonKey(name: 'location_address_postal_code') this.locationAddressPostalCode, // Mapped from snake_case
    @JsonKey(name: 'location_address_country_code') this.locationAddressCountryCode, // Mapped from snake_case
    @JsonKey(name: 'location_coordinates') this.locationCoordinates, // Mapped from snake_case
    @JsonKey(name: 'main_image_url') this.mainImageUrl, // Mapped from snake_case
    @JsonKey(name: 'video_url') this.videoUrl, // Mapped from snake_case
    @JsonKey(name: 'capacity') this.capacity, // nullable for debugging
    @JsonKey(name: 'is_free') this.isFree, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'lowest_ticket_price_cents') this.lowestTicketPriceCents, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'visibility') this.visibility, // nullable for debugging
    @JsonKey(name: 'published_at') this.publishedAt, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'created_at') this.createdAt, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'updated_at') this.updatedAt, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'trip_details') this.tripDetails, // Mapped from snake_case
    @JsonKey(name: 'itinerary_items') this.itineraryItems, // Mapped from snake_case
    @JsonKey(name: 'products') this.products, // Mapped from snake_case (assuming 'products' key in JSON)
  });

  factory FullEventDetailModel.fromJson(Map<String, dynamic> json) =>
      _$FullEventDetailModelFromJson(json);

  @JsonKey(name: 'id') final String? id; // uuid
  @JsonKey(name: 'organization_id') final String? organizationId; // uuid
  @JsonKey(name: 'created_by_profile_id') final String? createdByProfileId; // uuid
  @JsonKey(name: 'title') final String? title;
  @JsonKey(name: 'slug') final String? slug;
  @JsonKey(name: 'description_html') final String? descriptionHtml;
  @JsonKey(name: 'short_summary') final String? shortSummary;
  @JsonKey(name: 'primary_category_id') final String? primaryCategoryId; // uuid
  @JsonKey(name: 'status') final String? status; // entity_status enum
  @JsonKey(name: 'start_datetime') final DateTime? startDatetime;
  @JsonKey(name: 'end_datetime') final DateTime? endDatetime;
  @JsonKey(name: 'timezone') final String? timezone;
  @JsonKey(name: 'is_online_event') final bool? isOnlineEvent;
  @JsonKey(name: 'online_event_url') final String? onlineEventUrl;
  @JsonKey(name: 'location_name') final String? locationName;
  @JsonKey(name: 'location_address_street') final String? locationAddressStreet;
  @JsonKey(name: 'location_address_city') final String? locationAddressCity;
  @JsonKey(name: 'location_address_postal_code') final String? locationAddressPostalCode;
  @JsonKey(name: 'location_address_country_code') final String? locationAddressCountryCode;
  // Note: geography type might need custom JSON converter
  // For simplicity, representing as dynamic or a custom class
  @JsonKey(name: 'location_coordinates') final dynamic locationCoordinates; // geography(POINT, 4326)
  @JsonKey(name: 'main_image_url') final String? mainImageUrl;
  @JsonKey(name: 'video_url') final String? videoUrl;
  @JsonKey(name: 'capacity') final int? capacity;
  @JsonKey(name: 'is_free') final bool? isFree;
  @JsonKey(name: 'lowest_ticket_price_cents') final int? lowestTicketPriceCents;
  @JsonKey(name: 'visibility') final String? visibility; // visibility_enum enum
  @JsonKey(name: 'published_at') final DateTime? publishedAt;
  @JsonKey(name: 'created_at') final DateTime? createdAt;
  @JsonKey(name: 'updated_at') final DateTime? updatedAt;

  // Relationships / Joins
  @JsonKey(name: 'trip_details') final TripDetailsModel? tripDetails;
  @JsonKey(name: 'itinerary_items') final List<ItineraryItemModel>? itineraryItems;
  @JsonKey(name: 'products') final List<ProductModel>? products;


  Map<String, dynamic> toJson() => _$FullEventDetailModelToJson(this);

  @override
  List<Object?> get props => [
        id,
        organizationId,
        createdByProfileId,
        title,
        slug,
        descriptionHtml,
        shortSummary,
        primaryCategoryId,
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
        itineraryItems,
        products,
      ];
}

/// Represents the additional details for a trip-type event.
@JsonSerializable()
class TripDetailsModel extends Equatable {
  const TripDetailsModel({
    @JsonKey(name: 'event_id') this.eventId, // pk, fk to events(id) - nullable for debugging
    @JsonKey(name: 'destination_city') this.destinationCity,
    @JsonKey(name: 'destination_country_code') this.destinationCountryCode,
    @JsonKey(name: 'key_destinations_summary') this.keyDestinationsSummary,
    @JsonKey(name: 'itinerary_summary_html') this.itinerarySummaryHtml,
    @JsonKey(name: 'transport_overview_short') this.transportOverviewShort,
    @JsonKey(name: 'accommodation_overview_short') this.accommodationOverviewShort,
    @JsonKey(name: 'includes_transport') this.includesTransport, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'includes_accommodation') this.includesAccommodation, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'min_age_requirement') this.minAgeRequirement,
    @JsonKey(name: 'min_group_size') this.minGroupSize,
    @JsonKey(name: 'max_group_size') this.maxGroupSize,
    @JsonKey(name: 'private_booking_possible') this.privateBookingPossible, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'tour_type') this.tourType, // tour_type_enum enum
    @JsonKey(name: 'activity_level') this.activityLevel, // activity_level_enum enum
    @JsonKey(name: 'guide_languages') this.guideLanguages,
    @JsonKey(name: 'meeting_point_details') this.meetingPointDetails, // jsonb
    @JsonKey(name: 'ending_point_details') this.endingPointDetails, // jsonb
    @JsonKey(name: 'key_information_sections') this.keyInformationSections, // jsonb array
  });

  factory TripDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$TripDetailsModelFromJson(json);

  @JsonKey(name: 'event_id') final String? eventId; // uuid
  @JsonKey(name: 'destination_city') final String? destinationCity;
  @JsonKey(name: 'destination_country_code') final String? destinationCountryCode;
  @JsonKey(name: 'key_destinations_summary') final List<String>? keyDestinationsSummary;
  @JsonKey(name: 'itinerary_summary_html') final String? itinerarySummaryHtml;
  @JsonKey(name: 'transport_overview_short') final String? transportOverviewShort;
  @JsonKey(name: 'accommodation_overview_short') final String? accommodationOverviewShort;
  @JsonKey(name: 'includes_transport') final bool? includesTransport;
  @JsonKey(name: 'includes_accommodation') final bool? includesAccommodation;
  @JsonKey(name: 'min_age_requirement') final int? minAgeRequirement;
  @JsonKey(name: 'min_group_size') final int? minGroupSize;
  @JsonKey(name: 'max_group_size') final int? maxGroupSize;
  @JsonKey(name: 'private_booking_possible') final bool? privateBookingPossible;
  @JsonKey(name: 'tour_type') final String? tourType;
  @JsonKey(name: 'activity_level') final String? activityLevel;
  @JsonKey(name: 'guide_languages') final List<String>? guideLanguages;
  @JsonKey(name: 'meeting_point_details') final MeetingPointDetailsModel? meetingPointDetails; // jsonb
  @JsonKey(name: 'ending_point_details') final MeetingPointDetailsModel? endingPointDetails; // jsonb
  @JsonKey(name: 'key_information_sections') final List<KeyInformationSectionModel>? keyInformationSections; // jsonb array


  Map<String, dynamic> toJson() => _$TripDetailsModelToJson(this);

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
}

/// Represents an item in the itinerary of a trip/event.
@JsonSerializable()
class ItineraryItemModel extends Equatable {
   const ItineraryItemModel({
    @JsonKey(name: 'id') this.id, // pk, nullable for debugging
    @JsonKey(name: 'event_id') this.eventId, // fk to events(id)
    @JsonKey(name: 'day_number') this.dayNumber, // nullable for debugging
    @JsonKey(name: 'start_time') this.startTime, // time type might need custom converter, nullable for debugging
    @JsonKey(name: 'end_time') this.endTime, // time type might need custom converter, nullable for debugging
    @JsonKey(name: 'duration_minutes') this.durationMinutes, // nullable for debugging
    @JsonKey(name: 'title') this.title, // nullable for debugging
    @JsonKey(name: 'description_html') this.descriptionHtml, // Mapped from snake_case
    @JsonKey(name: 'location_name') this.locationName, // Mapped from snake_case
    @JsonKey(name: 'location_address') this.locationAddress, // Mapped from snake_case
    @JsonKey(name: 'location_coordinates') this.locationCoordinates, // Mapped from snake_case
    @JsonKey(name: 'item_type') this.itemType, // itinerary_item_type_enum enum
    @JsonKey(name: 'is_optional') this.isOptional, // nullable for debugging
    @JsonKey(name: 'display_order') this.displayOrder, // nullable for debugging
    @JsonKey(name: 'created_at') this.createdAt, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'updated_at') this.updatedAt, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'supplier_info_json') this.supplierInfoJson, // Mapped from snake_case
  });

  factory ItineraryItemModel.fromJson(Map<String, dynamic> json) =>
      _$ItineraryItemModelFromJson(json);

  @JsonKey(name: 'id') final String? id; // uuid
  @JsonKey(name: 'event_id') final String? eventId; // uuid
  @JsonKey(name: 'day_number') final int? dayNumber;
  // Need custom converters for time type, using DateTime for now
  @JsonKey(name: 'start_time') final DateTime? startTime;
  @JsonKey(name: 'end_time') final DateTime? endTime;
  @JsonKey(name: 'duration_minutes') final int? durationMinutes;
  @JsonKey(name: 'title') final String? title;
  @JsonKey(name: 'description_html') final String? descriptionHtml;
  @JsonKey(name: 'location_name') final String? locationName;
  @JsonKey(name: 'location_address') final String? locationAddress;
  @JsonKey(name: 'location_coordinates') final LocationCoordinatesModel? locationCoordinates; // geography(POINT, 4326)
  @JsonKey(name: 'item_type') final String? itemType; // itinerary_item_type_enum enum
  @JsonKey(name: 'is_optional') final bool? isOptional;
  @JsonKey(name: 'display_order') final int? displayOrder;
  @JsonKey(name: 'created_at') final DateTime? createdAt;
  @JsonKey(name: 'updated_at') final DateTime? updatedAt;
  @JsonKey(name: 'supplier_info_json') final dynamic? supplierInfoJson; // jsonb, made nullable

  Map<String, dynamic> toJson() => _$ItineraryItemModelToJson(this);

  @override
  List<Object?> get props => [
        id,
        eventId,
        dayNumber,
        startTime,
        endTime,
        durationMinutes,
        title,
        descriptionHtml,
        locationName,
        locationAddress,
        locationCoordinates,
        itemType,
        isOptional,
        displayOrder,
        createdAt,
        updatedAt,
        supplierInfoJson,
      ];
}

/// Represents the structure of the meeting_point_details and ending_point_details jsonb fields.
@JsonSerializable()
class MeetingPointDetailsModel extends Equatable {
  const MeetingPointDetailsModel({
    @JsonKey(name: 'description') this.description,
    @JsonKey(name: 'address') this.address,
    @JsonKey(name: 'coordinates') this.coordinates,
    @JsonKey(name: 'time') this.time, // nullable for debugging
    @JsonKey(name: 'instructions_html') this.instructionsHtml,
  });

  factory MeetingPointDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$MeetingPointDetailsModelFromJson(json);

  @JsonKey(name: 'description') final String? description;
  @JsonKey(name: 'address') final String? address;
  // Coordinates can be null, and the structure might vary, keeping dynamic for simplicity.
  @JsonKey(name: 'coordinates') final dynamic coordinates; // jsonb or geography point
  @JsonKey(name: 'time') final String? time;
  @JsonKey(name: 'instructions_html') final String? instructionsHtml;

  Map<String, dynamic> toJson() => _$MeetingPointDetailsModelToJson(this);

  @override
  List<Object?> get props => [
    description,
    address,
    coordinates,
    time,
    instructionsHtml,
  ];
}

/// Represents the structure of an item within the key_information_sections jsonb array.
@JsonSerializable()
class KeyInformationSectionModel extends Equatable {
   const KeyInformationSectionModel({
    @JsonKey(name: 'title') this.title, // nullable for debugging
    @JsonKey(name: 'content_html') this.contentHtml,
    @JsonKey(name: 'icon_identifier') this.iconIdentifier,
  });

  factory KeyInformationSectionModel.fromJson(Map<String, dynamic> json) =>
      _$KeyInformationSectionModelFromJson(json);

  @JsonKey(name: 'title') final String? title;
  @JsonKey(name: 'content_html') final String? contentHtml;
  @JsonKey(name: 'icon_identifier') final String? iconIdentifier;

  Map<String, dynamic> toJson() => _$KeyInformationSectionModelToJson(this);

  @override
  List<Object?> get props => [
    title,
    contentHtml,
    iconIdentifier,
  ];
}

/// Represents the structure of the location_coordinates geography(POINT, 4326) field.
// Note: geography type might need custom JSON converter. Keeping simple for now.
@JsonSerializable()
class LocationCoordinatesModel extends Equatable {
   const LocationCoordinatesModel({
    @JsonKey(name: 'latitude') this.latitude, // nullable for debugging
    @JsonKey(name: 'longitude') this.longitude, // nullable for debugging
  });

  factory LocationCoordinatesModel.fromJson(Map<String, dynamic> json) =>
      _$LocationCoordinatesModelFromJson(json);

  // Geography point often represented as { "latitude": ..., "longitude": ... }
  @JsonKey(name: 'latitude') final double? latitude;
  @JsonKey(name: 'longitude') final double? longitude;

  Map<String, dynamic> toJson() => _$LocationCoordinatesModelToJson(this);

  @override
  List<Object?> get props => [
    latitude,
    longitude,
  ];
}

/// Represents a product related to an event (ticket, add-on).
/// Simplified model for display in event details.
@JsonSerializable()
class ProductModel extends Equatable {
   const ProductModel({
    @JsonKey(name: 'id') this.id, // pk, nullable for debugging
    @JsonKey(name: 'event_id') this.eventId, // fk to events(id)
    @JsonKey(name: 'organization_id') this.organizationId, // fk to organizations(id)
    @JsonKey(name: 'name') this.name, // nullable for debugging
    @JsonKey(name: 'description_html') this.descriptionHtml, // Mapped from snake_case
    @JsonKey(name: 'type') this.type, // product_type_enum enum
    @JsonKey(name: 'parent_product_id') this.parentProductId, // fk to products(id)
    @JsonKey(name: 'unit_price_cents') this.unitPriceCents, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'currency') this.currency, // nullable for debugging
    @JsonKey(name: 'total_quantity_available') this.totalQuantityAvailable, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'remaining_quantity') this.remainingQuantity, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'max_per_order') this.maxPerOrder, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'min_per_order') this.minPerOrder, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'sale_start_datetime') this.saleStartDatetime, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'sale_end_datetime') this.saleEndDatetime, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'is_taxable') this.isTaxable, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'tax_code_id') this.taxCodeId, // Mapped from snake_case
    @JsonKey(name: 'requires_event_ticket') this.requiresEventTicket, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'requires_separate_verification_qr') this.requiresSeparateVerificationQr, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'is_standalone') this.isStandalone, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'is_active') this.isActive, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'display_order') this.displayOrder, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'metadata') this.metadata, // Mapped from snake_case
    @JsonKey(name: 'created_at') this.createdAt, // Mapped from snake_case, nullable for debugging
    @JsonKey(name: 'updated_at') this.updatedAt, // Mapped from snake_case, nullable for debugging
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  @JsonKey(name: 'id') final String? id; // uuid
  @JsonKey(name: 'event_id') final String? eventId; // uuid
  @JsonKey(name: 'organization_id') final String? organizationId; // uuid
  @JsonKey(name: 'name') final String? name;
  @JsonKey(name: 'description_html') final String? descriptionHtml;
  @JsonKey(name: 'type') final String? type; // product_type_enum enum
  @JsonKey(name: 'parent_product_id') final String? parentProductId; // uuid
  @JsonKey(name: 'unit_price_cents') final int? unitPriceCents;
  @JsonKey(name: 'currency') final String? currency;
  @JsonKey(name: 'total_quantity_available') final int? totalQuantityAvailable;
  @JsonKey(name: 'remaining_quantity') final int? remainingQuantity;
  @JsonKey(name: 'max_per_order') final int? maxPerOrder;
  @JsonKey(name: 'min_per_order') final int? minPerOrder;
  @JsonKey(name: 'sale_start_datetime') final DateTime? saleStartDatetime;
  @JsonKey(name: 'sale_end_datetime') final DateTime? saleEndDatetime;
  @JsonKey(name: 'is_taxable') final bool? isTaxable;
  @JsonKey(name: 'tax_code_id') final String? taxCodeId;
  @JsonKey(name: 'requires_event_ticket') final bool? requiresEventTicket;
  @JsonKey(name: 'requires_separate_verification_qr') final bool? requiresSeparateVerificationQr;
  @JsonKey(name: 'is_standalone') final bool? isStandalone;
  @JsonKey(name: 'is_active') final bool? isActive;
  @JsonKey(name: 'display_order') final int? displayOrder;
  @JsonKey(name: 'metadata') final dynamic? metadata; // jsonb
  @JsonKey(name: 'created_at') final DateTime? createdAt;
  @JsonKey(name: 'updated_at') final DateTime? updatedAt;

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  @override
  List<Object?> get props => [
        id,
        eventId,
        organizationId,
        name,
        descriptionHtml,
        type,
        parentProductId,
        unitPriceCents,
        currency,
        totalQuantityAvailable,
        remainingQuantity,
        maxPerOrder,
        minPerOrder,
        saleStartDatetime,
        saleEndDatetime,
        isTaxable,
        taxCodeId,
        requiresEventTicket,
        requiresSeparateVerificationQr,
        isStandalone,
        isActive,
        displayOrder,
        metadata,
        createdAt,
        updatedAt,
      ];
} 