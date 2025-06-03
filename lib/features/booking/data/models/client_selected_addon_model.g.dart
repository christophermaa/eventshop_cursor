// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_selected_addon_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientSelectedAddon _$ClientSelectedAddonFromJson(Map<String, dynamic> json) =>
    ClientSelectedAddon(
      productId: json['product_id'] as String,
      productName: json['product_name'] as String,
      productPriceCents: (json['product_price_cents'] as num).toInt(),
      quantity: (json['quantity'] as num).toInt(),
    );

Map<String, dynamic> _$ClientSelectedAddonToJson(
  ClientSelectedAddon instance,
) => <String, dynamic>{
  'product_id': instance.productId,
  'product_name': instance.productName,
  'product_price_cents': instance.productPriceCents,
  'quantity': instance.quantity,
};
