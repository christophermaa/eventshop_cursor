// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'client_cart_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ClientCart _$ClientCartFromJson(Map<String, dynamic> json) => ClientCart(
  id: json['id'] as String?,
  profileId: json['profile_id'] as String?,
  appliedPromoCodeId: json['applied_promo_code_id'] as String?,
  lastUpdatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  items: (json['items'] as List<dynamic>?)
      ?.map((e) => ClientCartItem.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ClientCartToJson(ClientCart instance) =>
    <String, dynamic>{
      'id': instance.id,
      'profile_id': instance.profileId,
      'applied_promo_code_id': instance.appliedPromoCodeId,
      'updated_at': instance.lastUpdatedAt?.toIso8601String(),
      'items': instance.items.map((e) => e.toJson()).toList(),
    };
