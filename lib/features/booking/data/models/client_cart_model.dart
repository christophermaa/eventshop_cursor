import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart'; // For generating client-side IDs if needed

import 'client_cart_item_model.dart';

part 'client_cart_model.g.dart'; // For json_serializable

@JsonSerializable(explicitToJson: true)
class ClientCart extends Equatable {
  final String id; // Corresponds to user_carts.id

  @JsonKey(name: 'profile_id')
  final String? profileId; // From user_carts.profile_id

  @JsonKey(name: 'applied_promo_code_id')
  final String? appliedPromoCodeId; // From user_carts.applied_promo_code_id

  @JsonKey(name: 'updated_at')
  final DateTime? lastUpdatedAt; // From user_carts.updated_at

  final List<ClientCartItem> items;

  // Client-side resolved fields, not directly from base get_user_active_cart JSON root
  // These would be populated by CartBloc after fetching promo details if needed
  @JsonKey(ignore: true)
  final String? appliedPromoCodeString;
  @JsonKey(ignore: true)
  final String? appliedPromoCodeDiscountType; // e.g., 'percentage', 'fixed_amount_cart'
  @JsonKey(ignore: true)
  final num? appliedPromoCodeDiscountValue;


  ClientCart({
    String? id,
    this.profileId,
    this.appliedPromoCodeId,
    this.lastUpdatedAt,
    List<ClientCartItem>? items,
    this.appliedPromoCodeString,
    this.appliedPromoCodeDiscountType,
    this.appliedPromoCodeDiscountValue,
  })  : id = id ?? const Uuid().v4(), // Generate client-side if cart is conceptual before DB
        items = items ?? [];

  ClientCart copyWith({
    String? id,
    String? profileId,
    String? appliedPromoCodeId,
    DateTime? lastUpdatedAt,
    List<ClientCartItem>? items,
    String? appliedPromoCodeString,
    String? appliedPromoCodeDiscountType,
    num? appliedPromoCodeDiscountValue,
    bool clearAppliedPromoCodeId = false, // Helper to nullify promo
    bool clearAppliedPromoCodeDetails = false, // Helper to nullify resolved details
  }) {
    return ClientCart(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      appliedPromoCodeId: clearAppliedPromoCodeId ? null : (appliedPromoCodeId ?? this.appliedPromoCodeId),
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
      items: items ?? this.items,
      appliedPromoCodeString: clearAppliedPromoCodeDetails ? null : (appliedPromoCodeString ?? this.appliedPromoCodeString),
      appliedPromoCodeDiscountType: clearAppliedPromoCodeDetails ? null : (appliedPromoCodeDiscountType ?? this.appliedPromoCodeDiscountType),
      appliedPromoCodeDiscountValue: clearAppliedPromoCodeDetails ? null : (appliedPromoCodeDiscountValue ?? this.appliedPromoCodeDiscountValue),
    );
  }

  factory ClientCart.fromJson(Map<String, dynamic> json) {
     // The RPC get_user_active_cart returns 'updated_at' at the top level of the cart object.
     // If your RPC returns it differently, adjust this.
    DateTime? updatedAt;
    if (json['updated_at'] != null) {
      updatedAt = DateTime.tryParse(json['updated_at'] as String);
    }

    return ClientCart(
      id: json['id'] as String?, // The RPC returns this
      profileId: json['profile_id'] as String?, // The RPC returns this
      appliedPromoCodeId: json['applied_promo_code_id'] as String?, // The RPC returns this
      lastUpdatedAt: updatedAt,
      items: (json['items'] as List<dynamic>? ?? [])
          .map((itemJson) =>
              ClientCartItem.fromJson(itemJson as Map<String, dynamic>))
          .toList(),
    );
  }


  Map<String, dynamic> toJson() => _$ClientCartToJson(this);

  @override
  List<Object?> get props => [
        id,
        profileId,
        appliedPromoCodeId,
        lastUpdatedAt,
        items,
        appliedPromoCodeString,
        appliedPromoCodeDiscountType,
        appliedPromoCodeDiscountValue,
      ];
}