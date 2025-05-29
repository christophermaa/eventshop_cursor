// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event_detail_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FullEventDetailModel _$FullEventDetailModelFromJson(
  Map<String, dynamic> json,
) => FullEventDetailModel(
  id: json['id'] as String?,
  organizationId: json['organization_id'] as String?,
  createdByProfileId: json['created_by_profile_id'] as String?,
  title: json['title'] as String?,
  slug: json['slug'] as String?,
  descriptionHtml: json['description_html'] as String?,
  shortSummary: json['short_summary'] as String?,
  primaryCategoryId: json['primary_category_id'] as String?,
  status: $enumDecodeNullable(_$EntityStatusEnumMap, json['status']),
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
  locationAddressPostalCode: json['location_address_postal_code'] as String?,
  locationAddressCountryCode: json['location_address_country_code'] as String?,
  locationCoordinates: json['location_coordinates'],
  mainImageUrl: json['main_image_url'] as String?,
  videoUrl: json['video_url'] as String?,
  capacity: (json['capacity'] as num?)?.toInt(),
  isFree: json['is_free'] as bool?,
  lowestTicketPriceCents: (json['lowest_ticket_price_cents'] as num?)?.toInt(),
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
  eventType: json['event_type'] as String?,
  concertDetails: json['concert_details'] == null
      ? null
      : ConcertDetailsModel.fromJson(
          json['concert_details'] as Map<String, dynamic>,
        ),
  tripDetails: json['trip_details'] == null
      ? null
      : TripDetailsModel.fromJson(json['trip_details'] as Map<String, dynamic>),
  itineraryItems: (json['itinerary_items'] as List<dynamic>?)
      ?.map((e) => ItineraryItemModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  products: (json['products'] as List<dynamic>?)
      ?.map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$FullEventDetailModelToJson(
  FullEventDetailModel instance,
) => <String, dynamic>{
  'event_type': instance.eventType,
  'concert_details': instance.concertDetails,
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

const _$EntityStatusEnumMap = {
  EntityStatus.draft: 'draft',
  EntityStatus.pendingApproval: 'pendingApproval',
  EntityStatus.pending: 'pending',
  EntityStatus.locked: 'locked',
  EntityStatus.approved: 'approved',
  EntityStatus.rejected: 'rejected',
  EntityStatus.pendingInvitation: 'pendingInvitation',
  EntityStatus.active: 'active',
  EntityStatus.inactive: 'inactive',
  EntityStatus.privatePublished: 'privatePublished',
  EntityStatus.published: 'published',
  EntityStatus.unlisted: 'unlisted',
  EntityStatus.canceled: 'canceled',
  EntityStatus.completed: 'completed',
  EntityStatus.archived: 'archived',
  EntityStatus.voided: 'voided',
  EntityStatus.checkedIn: 'checkedIn',
  EntityStatus.transferred: 'transferred',
  EntityStatus.trialing: 'trialing',
  EntityStatus.pastDue: 'pastDue',
  EntityStatus.unpaid: 'unpaid',
  EntityStatus.incomplete: 'incomplete',
  EntityStatus.pendingPayment: 'pendingPayment',
  EntityStatus.awaitingConfirmation: 'awaitingConfirmation',
  EntityStatus.processing: 'processing',
  EntityStatus.paid: 'paid',
  EntityStatus.failed: 'failed',
  EntityStatus.partiallyRefunded: 'partiallyRefunded',
  EntityStatus.refunded: 'refunded',
  EntityStatus.waiting: 'waiting',
  EntityStatus.notifiedAvailable: 'notifiedAvailable',
  EntityStatus.bookedFromWaitlist: 'bookedFromWaitlist',
  EntityStatus.expiredNotification: 'expiredNotification',
  EntityStatus.canceledByUser: 'canceledByUser',
};

ConcertDetailsModel _$ConcertDetailsModelFromJson(Map<String, dynamic> json) =>
    ConcertDetailsModel(
      artistNames: (json['artist_names'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      genreTags: (json['genre_tags'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      ageRestrictionDetails: json['age_restriction_details'] as String?,
      setTimesJson: json['set_times_json'],
    );

Map<String, dynamic> _$ConcertDetailsModelToJson(
  ConcertDetailsModel instance,
) => <String, dynamic>{
  'artist_names': instance.artistNames,
  'genre_tags': instance.genreTags,
  'age_restriction_details': instance.ageRestrictionDetails,
  'set_times_json': instance.setTimesJson,
};

ItineraryItemModel _$ItineraryItemModelFromJson(Map<String, dynamic> json) =>
    ItineraryItemModel(
      id: json['id'] as String,
      eventId: json['event_id'] as String,
      dayNumber: (json['day_number'] as num?)?.toInt(),
      startTime: const SupabaseTimeConverter().fromJson(
        json['start_time'] as String?,
      ),
      endTime: const SupabaseTimeConverter().fromJson(
        json['end_time'] as String?,
      ),
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
      title: json['title'] as String,
      descriptionHtml: json['description_html'] as String?,
      locationName: json['location_name'] as String?,
      locationAddress: json['location_address'] as String?,
      locationCoordinates: json['location_coordinates'] == null
          ? null
          : LocationCoordinatesModel.fromJson(
              json['location_coordinates'] as Map<String, dynamic>,
            ),
      itemType: const ItineraryItemTypeEnumConverter().fromJson(
        json['item_type'] as String,
      ),
      isOptional: json['is_optional'] as bool? ?? false,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      supplierInfoJson: json['supplier_info_json'],
    );

Map<String, dynamic> _$ItineraryItemModelToJson(
  ItineraryItemModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'event_id': instance.eventId,
  'day_number': instance.dayNumber,
  'start_time': const SupabaseTimeConverter().toJson(instance.startTime),
  'end_time': const SupabaseTimeConverter().toJson(instance.endTime),
  'duration_minutes': instance.durationMinutes,
  'title': instance.title,
  'description_html': instance.descriptionHtml,
  'location_name': instance.locationName,
  'location_address': instance.locationAddress,
  'location_coordinates': instance.locationCoordinates,
  'item_type': const ItineraryItemTypeEnumConverter().toJson(instance.itemType),
  'is_optional': instance.isOptional,
  'display_order': instance.displayOrder,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'supplier_info_json': instance.supplierInfoJson,
};

MeetingPointDetailsModel _$MeetingPointDetailsModelFromJson(
  Map<String, dynamic> json,
) => MeetingPointDetailsModel(
  description: json['description'] as String?,
  address: json['address'] as String?,
  coordinates: json['coordinates'],
  time: json['time'] as String?,
  instructionsHtml: json['instructions_html'] as String?,
);

Map<String, dynamic> _$MeetingPointDetailsModelToJson(
  MeetingPointDetailsModel instance,
) => <String, dynamic>{
  'description': instance.description,
  'address': instance.address,
  'coordinates': instance.coordinates,
  'time': instance.time,
  'instructions_html': instance.instructionsHtml,
};

KeyInformationSectionModel _$KeyInformationSectionModelFromJson(
  Map<String, dynamic> json,
) => KeyInformationSectionModel(
  title: json['title'] as String?,
  contentHtml: json['content_html'] as String?,
  iconIdentifier: json['icon_identifier'] as String?,
);

Map<String, dynamic> _$KeyInformationSectionModelToJson(
  KeyInformationSectionModel instance,
) => <String, dynamic>{
  'title': instance.title,
  'content_html': instance.contentHtml,
  'icon_identifier': instance.iconIdentifier,
};

LocationCoordinatesModel _$LocationCoordinatesModelFromJson(
  Map<String, dynamic> json,
) => LocationCoordinatesModel(
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
);

Map<String, dynamic> _$LocationCoordinatesModelToJson(
  LocationCoordinatesModel instance,
) => <String, dynamic>{
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
  id: json['id'] as String?,
  eventId: json['event_id'] as String?,
  organizationId: json['organization_id'] as String?,
  name: json['name'] as String?,
  descriptionHtml: json['description_html'] as String?,
  type: const NullableProductTypeEnumConverter().fromJson(
    json['type'] as String?,
  ),
  parentProductId: json['parent_product_id'] as String?,
  unitPriceCents: (json['unit_price_cents'] as num?)?.toInt(),
  currency: json['currency'] as String?,
  totalQuantityAvailable: (json['total_quantity_available'] as num?)?.toInt(),
  remainingQuantity: (json['remaining_quantity'] as num?)?.toInt(),
  minPerOrder: (json['min_per_order'] as num?)?.toInt(),
  maxPerOrder: (json['max_per_order'] as num?)?.toInt(),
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
  status: $enumDecodeNullable(_$EntityStatusEnumMap, json['status']),
);

Map<String, dynamic> _$ProductModelToJson(
  ProductModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'event_id': instance.eventId,
  'organization_id': instance.organizationId,
  'name': instance.name,
  'description_html': instance.descriptionHtml,
  'type': const NullableProductTypeEnumConverter().toJson(instance.type),
  'parent_product_id': instance.parentProductId,
  'unit_price_cents': instance.unitPriceCents,
  'currency': instance.currency,
  'total_quantity_available': instance.totalQuantityAvailable,
  'remaining_quantity': instance.remainingQuantity,
  'min_per_order': instance.minPerOrder,
  'max_per_order': instance.maxPerOrder,
  'sale_start_datetime': instance.saleStartDatetime?.toIso8601String(),
  'sale_end_datetime': instance.saleEndDatetime?.toIso8601String(),
  'is_taxable': instance.isTaxable,
  'tax_code_id': instance.taxCodeId,
  'requires_event_ticket': instance.requiresEventTicket,
  'requires_separate_verification_qr': instance.requiresSeparateVerificationQr,
  'is_standalone': instance.isStandalone,
  'is_active': instance.isActive,
  'display_order': instance.displayOrder,
  'metadata': instance.metadata,
  'created_at': instance.createdAt?.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'status': instance.status,
};
