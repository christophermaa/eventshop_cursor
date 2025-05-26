// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_detail_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FullEventDetailModel _$FullEventDetailModelFromJson(
        Map<String, dynamic> json) =>
    FullEventDetailModel(
      id: json['id'] as String?,
      organizationId: json['organization_id'] as String?,
      createdByProfileId: json['created_by_profile_id'] as String?,
      title: json['title'] as String?,
      slug: json['slug'] as String?,
      descriptionHtml: json['description_html'] as String?,
      shortSummary: json['short_summary'] as String?,
      primaryCategoryId: json['primary_category_id'] as String?,
      status: json['status'] as String?,
      startDatetime: json['start_datetime'] == null
          ? null
          : DateTime.parse(json['start_datetime'] as String),
      endDatetime: json['end_datetime'] == null
          ? null
          : DateTime.parse(json['end_datetime'] as String),
      timezone: json['timezone'] as String?,
      isOnlineEvent: json['is_online_event'] as bool?,
      onlineEventUrl: json['online_event_url'] as String?,
      locationName: json['location_name'] as String?,
      locationAddressStreet: json['location_address_street'] as String?,
      locationAddressCity: json['location_address_city'] as String?,
      locationAddressPostalCode:
          json['location_address_postal_code'] as String?,
      locationAddressCountryCode:
          json['location_address_country_code'] as String?,
      locationCoordinates: json['location_coordinates'],
      mainImageUrl: json['main_image_url'] as String?,
      videoUrl: json['video_url'] as String?,
      capacity: (json['capacity'] as num?)?.toInt(),
      isFree: json['is_free'] as bool?,
      lowestTicketPriceCents:
          (json['lowest_ticket_price_cents'] as num?)?.toInt(),
      visibility: json['visibility'] as String?,
      publishedAt: json['published_at'] == null
          ? null
          : DateTime.parse(json['published_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      tripDetails: json['trip_details'] == null
          ? null
          : TripDetailsModel.fromJson(
              json['trip_details'] as Map<String, dynamic>),
      itineraryItems: (json['itinerary_items'] as List<dynamic>?)
          ?.map((e) => ItineraryItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      products: (json['products'] as List<dynamic>?)
          ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$FullEventDetailModelToJson(
        FullEventDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'organization_id': instance.organizationId,
      'created_by_profile_id': instance.createdByProfileId,
      'title': instance.title,
      'slug': instance.slug,
      'description_html': instance.descriptionHtml,
      'short_summary': instance.shortSummary,
      'primary_category_id': instance.primaryCategoryId,
      'status': instance.status,
      'start_datetime': instance.startDatetime?.toIso8601String(),
      'end_datetime': instance.endDatetime?.toIso8601String(),
      'timezone': instance.timezone,
      'is_online_event': instance.isOnlineEvent,
      'online_event_url': instance.onlineEventUrl,
      'location_name': instance.locationName,
      'location_address_street': instance.locationAddressStreet,
      'location_address_city': instance.locationAddressCity,
      'location_address_postal_code': instance.locationAddressPostalCode,
      'location_address_country_code': instance.locationAddressCountryCode,
      'location_coordinates': instance.locationCoordinates,
      'main_image_url': instance.mainImageUrl,
      'video_url': instance.videoUrl,
      'capacity': instance.capacity,
      'is_free': instance.isFree,
      'lowest_ticket_price_cents': instance.lowestTicketPriceCents,
      'visibility': instance.visibility,
      'published_at': instance.publishedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'trip_details': instance.tripDetails,
      'itinerary_items': instance.itineraryItems,
      'products': instance.products,
    };

TripDetailsModel _$TripDetailsModelFromJson(Map<String, dynamic> json) =>
    TripDetailsModel(
      eventId: json['event_id'] as String?,
      destinationCity: json['destination_city'] as String?,
      destinationCountryCode: json['destination_country_code'] as String?,
      keyDestinationsSummary:
          (json['key_destinations_summary'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList(),
      itinerarySummaryHtml: json['itinerary_summary_html'] as String?,
      transportOverviewShort: json['transport_overview_short'] as String?,
      accommodationOverviewShort:
          json['accommodation_overview_short'] as String?,
      includesTransport: json['includes_transport'] as bool?,
      includesAccommodation: json['includes_accommodation'] as bool?,
      minAgeRequirement: (json['min_age_requirement'] as num?)?.toInt(),
      minGroupSize: (json['min_group_size'] as num?)?.toInt(),
      maxGroupSize: (json['max_group_size'] as num?)?.toInt(),
      privateBookingPossible: json['private_booking_possible'] as bool?,
      tourType: json['tour_type'] as String?,
      activityLevel: json['activity_level'] as String?,
      guideLanguages: (json['guide_languages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      meetingPointDetails: json['meeting_point_details'] == null
          ? null
          : MeetingPointDetailsModel.fromJson(
              json['meeting_point_details'] as Map<String, dynamic>),
      endingPointDetails: json['ending_point_details'] == null
          ? null
          : MeetingPointDetailsModel.fromJson(
              json['ending_point_details'] as Map<String, dynamic>),
      keyInformationSections: (json['key_information_sections']
              as List<dynamic>?)
          ?.map((e) =>
              KeyInformationSectionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TripDetailsModelToJson(TripDetailsModel instance) =>
    <String, dynamic>{
      'event_id': instance.eventId,
      'destination_city': instance.destinationCity,
      'destination_country_code': instance.destinationCountryCode,
      'key_destinations_summary': instance.keyDestinationsSummary,
      'itinerary_summary_html': instance.itinerarySummaryHtml,
      'transport_overview_short': instance.transportOverviewShort,
      'accommodation_overview_short': instance.accommodationOverviewShort,
      'includes_transport': instance.includesTransport,
      'includes_accommodation': instance.includesAccommodation,
      'min_age_requirement': instance.minAgeRequirement,
      'min_group_size': instance.minGroupSize,
      'max_group_size': instance.maxGroupSize,
      'private_booking_possible': instance.privateBookingPossible,
      'tour_type': instance.tourType,
      'activity_level': instance.activityLevel,
      'guide_languages': instance.guideLanguages,
      'meeting_point_details': instance.meetingPointDetails,
      'ending_point_details': instance.endingPointDetails,
      'key_information_sections': instance.keyInformationSections,
    };

ItineraryItemModel _$ItineraryItemModelFromJson(Map<String, dynamic> json) =>
    ItineraryItemModel(
      id: json['id'] as String?,
      eventId: json['event_id'] as String?,
      dayNumber: (json['day_number'] as num?)?.toInt(),
      startTime: json['start_time'] == null
          ? null
          : DateTime.parse(json['start_time'] as String),
      endTime: json['end_time'] == null
          ? null
          : DateTime.parse(json['end_time'] as String),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
      title: json['title'] as String?,
      descriptionHtml: json['description_html'] as String?,
      locationName: json['location_name'] as String?,
      locationAddress: json['location_address'] as String?,
      locationCoordinates: json['location_coordinates'] == null
          ? null
          : LocationCoordinatesModel.fromJson(
              json['location_coordinates'] as Map<String, dynamic>),
      itemType: json['item_type'] as String?,
      isOptional: json['is_optional'] as bool?,
      displayOrder: (json['display_order'] as num?)?.toInt(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      supplierInfoJson: json['supplier_info_json'],
    );

Map<String, dynamic> _$ItineraryItemModelToJson(ItineraryItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_id': instance.eventId,
      'day_number': instance.dayNumber,
      'start_time': instance.startTime?.toIso8601String(),
      'end_time': instance.endTime?.toIso8601String(),
      'duration_minutes': instance.durationMinutes,
      'title': instance.title,
      'description_html': instance.descriptionHtml,
      'location_name': instance.locationName,
      'location_address': instance.locationAddress,
      'location_coordinates': instance.locationCoordinates,
      'item_type': instance.itemType,
      'is_optional': instance.isOptional,
      'display_order': instance.displayOrder,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'supplier_info_json': instance.supplierInfoJson,
    };

MeetingPointDetailsModel _$MeetingPointDetailsModelFromJson(
        Map<String, dynamic> json) =>
    MeetingPointDetailsModel(
      description: json['description'] as String?,
      address: json['address'] as String?,
      coordinates: json['coordinates'],
      time: json['time'] as String?,
      instructionsHtml: json['instructions_html'] as String?,
    );

Map<String, dynamic> _$MeetingPointDetailsModelToJson(
        MeetingPointDetailsModel instance) =>
    <String, dynamic>{
      'description': instance.description,
      'address': instance.address,
      'coordinates': instance.coordinates,
      'time': instance.time,
      'instructions_html': instance.instructionsHtml,
    };

KeyInformationSectionModel _$KeyInformationSectionModelFromJson(
        Map<String, dynamic> json) =>
    KeyInformationSectionModel(
      title: json['title'] as String?,
      contentHtml: json['content_html'] as String?,
      iconIdentifier: json['icon_identifier'] as String?,
    );

Map<String, dynamic> _$KeyInformationSectionModelToJson(
        KeyInformationSectionModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'content_html': instance.contentHtml,
      'icon_identifier': instance.iconIdentifier,
    };

LocationCoordinatesModel _$LocationCoordinatesModelFromJson(
        Map<String, dynamic> json) =>
    LocationCoordinatesModel(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$LocationCoordinatesModelToJson(
        LocationCoordinatesModel instance) =>
    <String, dynamic>{
      'latitude': instance.latitude,
      'longitude': instance.longitude,
    };

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
      id: json['id'] as String?,
      eventId: json['event_id'] as String?,
      organizationId: json['organization_id'] as String?,
      name: json['name'] as String?,
      descriptionHtml: json['description_html'] as String?,
      type: json['type'] as String?,
      parentProductId: json['parent_product_id'] as String?,
      unitPriceCents: (json['unit_price_cents'] as num?)?.toInt(),
      currency: json['currency'] as String?,
      totalQuantityAvailable:
          (json['total_quantity_available'] as num?)?.toInt(),
      remainingQuantity: (json['remaining_quantity'] as num?)?.toInt(),
      maxPerOrder: (json['max_per_order'] as num?)?.toInt(),
      minPerOrder: (json['min_per_order'] as num?)?.toInt(),
      saleStartDatetime: json['sale_start_datetime'] == null
          ? null
          : DateTime.parse(json['sale_start_datetime'] as String),
      saleEndDatetime: json['sale_end_datetime'] == null
          ? null
          : DateTime.parse(json['sale_end_datetime'] as String),
      isTaxable: json['is_taxable'] as bool?,
      taxCodeId: json['tax_code_id'] as String?,
      requiresEventTicket: json['requires_event_ticket'] as bool?,
      requiresSeparateVerificationQr:
          json['requires_separate_verification_qr'] as bool?,
      isStandalone: json['is_standalone'] as bool?,
      isActive: json['is_active'] as bool?,
      displayOrder: (json['display_order'] as num?)?.toInt(),
      metadata: json['metadata'],
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'event_id': instance.eventId,
      'organization_id': instance.organizationId,
      'name': instance.name,
      'description_html': instance.descriptionHtml,
      'type': instance.type,
      'parent_product_id': instance.parentProductId,
      'unit_price_cents': instance.unitPriceCents,
      'currency': instance.currency,
      'total_quantity_available': instance.totalQuantityAvailable,
      'remaining_quantity': instance.remainingQuantity,
      'max_per_order': instance.maxPerOrder,
      'min_per_order': instance.minPerOrder,
      'sale_start_datetime': instance.saleStartDatetime?.toIso8601String(),
      'sale_end_datetime': instance.saleEndDatetime?.toIso8601String(),
      'is_taxable': instance.isTaxable,
      'tax_code_id': instance.taxCodeId,
      'requires_event_ticket': instance.requiresEventTicket,
      'requires_separate_verification_qr':
          instance.requiresSeparateVerificationQr,
      'is_standalone': instance.isStandalone,
      'is_active': instance.isActive,
      'display_order': instance.displayOrder,
      'metadata': instance.metadata,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
