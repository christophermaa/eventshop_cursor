/// Data models for the Event Details feature.
///
/// These models represent the data structures fetched from the backend
/// for displaying detailed information about a specific event or trip.

import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:eventshop_cursor/shared/models/enum/entity_status_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/itinerary_item_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/tour_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/participant_field_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/visibility_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/discount_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/discount_application_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/review_entity_type_enum.dart';
import 'package:eventshop_cursor/shared/models/enum/saved_item_entity_type_enum.dart';
import 'package:intl/intl.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';

// We might need models from shared/models later, but for now,
// let's focus on the data directly related to event details as per schema.

part 'event_detail_models.g.dart';

// Custom JsonConverter for Supabase 'time' type (HH:mm:ss)
class SupabaseTimeConverter implements JsonConverter<DateTime?, String?> {
  const SupabaseTimeConverter();

  @override
  DateTime? fromJson(String? jsonValue) {
    if (jsonValue == null || jsonValue.isEmpty) {
      return null;
    }
    try {
      final parts = jsonValue.split(':');
      if (parts.length < 2) { // Expect at least HH:mm
        print('Warning: Invalid time string format for SupabaseTimeConverter: $jsonValue');
        return null; 
      }
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      // Handle potential fractional seconds from DB by splitting on '.' if present
      final second = parts.length > 2 ? int.parse(parts[2].split('.')[0]) : 0;

      // Use a fixed date (Unix epoch in UTC) for consistency with time-only values
      return DateTime.utc(1970, 1, 1, hour, minute, second);
    } catch (e) {
      print('Error converting time string "$jsonValue" to DateTime: $e');
      return null; // Or handle error as appropriate
    }
  }

  @override
  String? toJson(DateTime? dateTime) {
    if (dateTime == null) {
      return null;
    }
    // Format as HH:mm:ss. Ensure UTC if the DateTime object might be local.
    // If the DateTime from fromJson is always UTC, then .toUtc() here is for safety.
    return DateFormat('HH:mm:ss').format(dateTime.toUtc());
  }
}


/// Represents the detailed information for an event, potentially including
/// trip-specific details and itinerary.
@JsonSerializable()
class FullEventDetailModel extends Equatable {
  @JsonKey(name: 'event_type') final String? eventType;
  @JsonKey(name: 'concert_details') final ConcertDetailsModel? concertDetails;
  const FullEventDetailModel({
    this.id,
    this.organizationId,
    this.createdByProfileId,
    this.title,
    this.slug,
    this.descriptionHtml,
    this.shortSummary,
    this.primaryCategoryId,
    this.status,
    this.startDatetime,
    this.endDatetime,
    this.timezone,
    this.isOnlineEvent,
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
    this.isFree,
    this.lowestTicketPriceCents,
    this.visibility,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.eventType,
    this.concertDetails,
    this.tripDetails,
    this.itineraryItems,
    this.products,
  });

  factory FullEventDetailModel.fromJson(Map<String, dynamic> json) {
    // Pre-process trip_details from Supabase, which might be a list
    final dynamic rawTripDetails = json['trip_details'];
    if (rawTripDetails is List) {
      if (rawTripDetails.isNotEmpty && rawTripDetails.first is Map<String, dynamic>) {
        json['trip_details'] = rawTripDetails.first as Map<String, dynamic>;
      } else {
        // If it's an empty list or list of non-maps, treat as null
        json['trip_details'] = null;
      }
    } else if (rawTripDetails != null && rawTripDetails is! Map<String, dynamic>) {
      // If it's not a List, not null, and not a Map, also treat as null to be safe.
      // This handles unexpected data types for trip_details before passing to TripDetailsModel.fromJson.
      print('Warning: FullEventDetailModel.fromJson: trip_details was of unexpected type: ${rawTripDetails.runtimeType}. Setting to null.');
      json['trip_details'] = null;
    }
    // else if rawTripDetails is already a Map<String, dynamic> or null, it's fine.

    return _$FullEventDetailModelFromJson(json);
  }

  @JsonKey(name: 'id') final String? id; // uuid
  @JsonKey(name: 'organization_id') final String? organizationId; // uuid
  @JsonKey(name: 'created_by_profile_id') final String? createdByProfileId; // uuid
  @JsonKey(name: 'title') final String? title;
  @JsonKey(name: 'slug') final String? slug;
  @JsonKey(name: 'description_html') final String? descriptionHtml;
  @JsonKey(name: 'short_summary') final String? shortSummary;
  @JsonKey(name: 'primary_category_id') final String? primaryCategoryId; // uuid
  /// The status of the event (e.g., draft, published, canceled). See [EntityStatus].
  @JsonKey(name: 'status') final EntityStatus? status;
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
        eventType,
        concertDetails,
        products,
      ];
}

/// Represents details specific to a concert event.
@JsonSerializable()
class ConcertDetailsModel extends Equatable {
  @JsonKey(name: 'artist_names')
  final List<String>? artistNames;
  @JsonKey(name: 'genre_tags')
  final List<String>? genreTags;
  @JsonKey(name: 'age_restriction_details')
  final String? ageRestrictionDetails;
  @JsonKey(name: 'set_times_json')
  final dynamic setTimesJson; // Can be a Map<String, dynamic> or a custom class

  const ConcertDetailsModel({
    this.artistNames,
    this.genreTags,
    this.ageRestrictionDetails,
    this.setTimesJson,
  });

  factory ConcertDetailsModel.fromJson(Map<String, dynamic> json) =>
      _$ConcertDetailsModelFromJson(json);
  Map<String, dynamic> toJson() => _$ConcertDetailsModelToJson(this);

  @override
  List<Object?> get props => [
        artistNames,
        genreTags,
        ageRestrictionDetails,
        setTimesJson,
      ];
}

/// Represents an item in the itinerary of a trip/event.
@JsonSerializable()
class ItineraryItemModel extends Equatable {
  const ItineraryItemModel({
    required this.id,
    required this.eventId,
    this.dayNumber,
    this.startTime,
    this.endTime,
    this.durationMinutes,
    required this.title,
    this.descriptionHtml,
    this.locationName,
    this.locationAddress,
    this.locationCoordinates,
    required this.itemType,
    required this.isOptional,
    required this.displayOrder,
    required this.createdAt,
    required this.updatedAt,
    this.supplierInfoJson,
  });

  factory ItineraryItemModel.fromJson(Map<String, dynamic> json) =>
      _$ItineraryItemModelFromJson(json);

  @JsonKey(name: 'id') final String id;
  @JsonKey(name: 'event_id') final String eventId;
  @JsonKey(name: 'day_number') final int? dayNumber;
  @SupabaseTimeConverter()
  @JsonKey(name: 'start_time') final DateTime? startTime;
  @SupabaseTimeConverter()
  @JsonKey(name: 'end_time') final DateTime? endTime;
  @JsonKey(name: 'duration_minutes') final int? durationMinutes;
  @JsonKey(name: 'title') final String title;
  @JsonKey(name: 'description_html') final String? descriptionHtml;
  @JsonKey(name: 'location_name') final String? locationName;
  @JsonKey(name: 'location_address') final String? locationAddress;
  @JsonKey(name: 'location_coordinates') final LocationCoordinatesModel? locationCoordinates; // Corrected type
  @ItineraryItemTypeEnumConverter()
  @JsonKey(name: 'item_type') final ItineraryItemTypeEnum itemType;
  @JsonKey(name: 'is_optional', defaultValue: false) final bool isOptional;
  @JsonKey(name: 'display_order', defaultValue: 0) final int displayOrder;
  @JsonKey(name: 'created_at') final DateTime createdAt;
  @JsonKey(name: 'updated_at') final DateTime updatedAt;
  @JsonKey(name: 'supplier_info_json') final dynamic supplierInfoJson; // jsonb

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
    this.id,
    this.eventId,
    this.organizationId,
    this.name,
    this.descriptionHtml,
    this.type,
    this.parentProductId,
    this.unitPriceCents,
    this.currency,
    this.totalQuantityAvailable,
    this.remainingQuantity,
    this.minPerOrder,
    this.maxPerOrder,
    this.saleStartDatetime,
    this.saleEndDatetime,
    this.isTaxable,
    this.taxCodeId,
    this.requiresEventTicket,
    this.requiresSeparateVerificationQr,
    this.isStandalone,
    this.isActive,
    this.displayOrder,
    this.metadata,
    this.createdAt,
    this.updatedAt,
    this.status,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  @JsonKey(name: 'id') final String? id; // uuid
  @JsonKey(name: 'event_id') final String? eventId; // uuid
  @JsonKey(name: 'organization_id') final String? organizationId; // uuid
  @JsonKey(name: 'name') final String? name;
  @JsonKey(name: 'description_html') final String? descriptionHtml;
  @NullableProductTypeEnumConverter() @JsonKey(name: 'type') final ProductTypeEnum? type; // product_type_enum enum
  @JsonKey(name: 'parent_product_id') final String? parentProductId; // uuid
  @JsonKey(name: 'unit_price_cents') final int? unitPriceCents;
  @JsonKey(name: 'currency') final String? currency;
  @JsonKey(name: 'total_quantity_available') final int? totalQuantityAvailable;
  @JsonKey(name: 'remaining_quantity') final int? remainingQuantity;
  @JsonKey(name: 'min_per_order') final int? minPerOrder;
  @JsonKey(name: 'max_per_order') final int? maxPerOrder;
  @JsonKey(name: 'sale_start_datetime') final DateTime? saleStartDatetime;
  @JsonKey(name: 'sale_end_datetime') final DateTime? saleEndDatetime;
  @JsonKey(name: 'is_taxable') final bool? isTaxable;
  @JsonKey(name: 'tax_code_id') final String? taxCodeId;
  @JsonKey(name: 'requires_event_ticket') final bool? requiresEventTicket;
  @JsonKey(name: 'requires_separate_verification_qr') final bool? requiresSeparateVerificationQr;
  @JsonKey(name: 'is_standalone') final bool? isStandalone;
  @JsonKey(name: 'is_active') final bool? isActive;
  @JsonKey(name: 'display_order') final int? displayOrder;
  @JsonKey(name: 'metadata') final dynamic metadata; // jsonb
  @JsonKey(name: 'created_at') final DateTime? createdAt;
  @JsonKey(name: 'updated_at') final DateTime? updatedAt;
  /// The status of the product (e.g., active, inactive, archived). See [EntityStatus].
  @JsonKey(name: 'status') final EntityStatus? status;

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
        minPerOrder,
        maxPerOrder,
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
        status, // Added status to props
      ];
} 