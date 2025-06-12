// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
  id: json['id'] as String,
  eventId: json['event_id'] as String?,
  organizationId: json['organization_id'] as String,
  name: json['name'] as String,
  descriptionHtml: json['description_html'] as String?,
  type: $enumDecode(_$ProductTypeEnumEnumMap, json['type']),
  parentProductId: json['parent_product_id'] as String?,
  unitPriceCents: (json['unit_price_cents'] as num).toInt(),
  currency: json['currency'] as String,
  totalQuantityAvailable: (json['total_quantity_available'] as num?)?.toInt(),
  remainingQuantity: (json['remaining_quantity'] as num?)?.toInt(),
  maxPerOrder: (json['max_per_order'] as num?)?.toInt(),
  minPerOrder: (json['min_per_order'] as num?)?.toInt(),
  saleStartDatetime: json['sale_start_datetime'] == null
      ? null
      : DateTime.parse(json['sale_start_datetime'] as String),
  saleEndDatetime: json['sale_end_datetime'] == null
      ? null
      : DateTime.parse(json['sale_end_datetime'] as String),
  isTaxable: json['is_taxable'] as bool,
  taxCodeId: json['tax_code_id'] as String?,
  requiresEventTicket: json['requires_event_ticket'] as bool,
  requiresSeparateVerificationQr:
      json['requires_separate_verification_qr'] as bool,
  isStandalone: json['is_standalone'] as bool,
  isActive: json['is_active'] as bool,
  displayOrder: (json['display_order'] as num).toInt(),
  imageUrl: json['image_url'] as String?,
  metadata: json['metadata'] as Map<String, dynamic>?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$ProductModelToJson(
  ProductModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'event_id': instance.eventId,
  'organization_id': instance.organizationId,
  'name': instance.name,
  'description_html': instance.descriptionHtml,
  'type': _$ProductTypeEnumEnumMap[instance.type]!,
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
  'requires_separate_verification_qr': instance.requiresSeparateVerificationQr,
  'is_standalone': instance.isStandalone,
  'is_active': instance.isActive,
  'display_order': instance.displayOrder,
  'image_url': instance.imageUrl,
  'metadata': instance.metadata,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$ProductTypeEnumEnumMap = {
  ProductTypeEnum.ticketBase: 'ticket_base',
  ProductTypeEnum.ticketTier: 'ticket_tier',
  ProductTypeEnum.addonActivity: 'addon_activity',
  ProductTypeEnum.addonRental: 'addon_rental',
  ProductTypeEnum.addonService: 'addon_service',
  ProductTypeEnum.addonFoodBev: 'addon_food_bev',
  ProductTypeEnum.merchandiseEvent: 'merchandise_event',
  ProductTypeEnum.merchandiseOrg: 'merchandise_org',
};
