// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_cart_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientCartItem _$ClientCartItemFromJson(Map<String, dynamic> json) =>
    ClientCartItem(
      id: json['id'] as String?,
      baseProductId: json['base_product_id'] as String,
      baseProductName: json['base_product_name'] as String,
      baseProductPriceCents: (json['base_product_price_cents'] as num).toInt(),
      attendeeName: json['attendee_name'] as String?,
      selectedAddons: (json['selected_addons'] as List<dynamic>?)
          ?.map((e) => ClientSelectedAddon.fromJson(e as Map<String, dynamic>))
          .toList(),
      customFormData: json['custom_form_data'] as Map<String, dynamic>? ?? {},
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPriceAtAddCents: (json['unit_price_at_add_cents'] as num?)?.toInt(),
      parentEventProductId: json['parent_event_product_id'] as String?,
      eventId: json['event_id'] as String?,
    );

Map<String, dynamic> _$ClientCartItemToJson(
  ClientCartItem instance,
) => <String, dynamic>{
  'id': instance.id,
  'base_product_id': instance.baseProductId,
  'base_product_name': instance.baseProductName,
  'base_product_price_cents': instance.baseProductPriceCents,
  'attendee_name': instance.attendeeName,
  'quantity': instance.quantity,
  'selected_addons': instance.selectedAddons.map((e) => e.toJson()).toList(),
  'custom_form_data': instance.customFormData,
  'unit_price_at_add_cents': instance.unitPriceAtAddCents,
  'parent_event_product_id': instance.parentEventProductId,
  'event_id': instance.eventId,
};
