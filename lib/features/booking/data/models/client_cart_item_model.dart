import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:uuid/uuid.dart'; // For generating client-side IDs if needed before DB sync

import 'client_selected_addon_model.dart';

part 'client_cart_item_model.g.dart'; // For json_serializable

@JsonSerializable(explicitToJson: true)
class ClientCartItem extends Equatable {
  final String id; // Corresponds to user_cart_items.id

  @JsonKey(name: 'base_product_id')
  final String baseProductId;

  @JsonKey(name: 'base_product_name')
  final String baseProductName;

  @JsonKey(name: 'base_product_price_cents')
  final int baseProductPriceCents; // Current price from products table

  @JsonKey(name: 'attendee_name')
  final String? attendeeName;

  final int quantity; // Always 1 as per design

  @JsonKey(name: 'selected_addons')
  final List<ClientSelectedAddon> selectedAddons;

  @JsonKey(name: 'custom_form_data', defaultValue: {})
  final Map<String, dynamic> customFormData; // Key: customFieldDefId

  @JsonKey(name: 'unit_price_at_add_cents')
  final int? unitPriceAtAddCents; // Snapshot from user_cart_items

  // Not directly from DB, but useful if you need to link back to ClientCart
  // This would typically be set by the CartBloc when constructing the full ClientCart
  @JsonKey(ignore: true)
  final String? cartId;

  @JsonKey(name: 'parent_event_product_id')
  final String? parentEventProductId; // ID of the main event/tour ProductModel

  @JsonKey(name: 'event_id')
  final String? eventId; // UUID of the event from the 'events' table

  ClientCartItem({
    String? id,
    this.cartId,
    required this.baseProductId,
    required this.baseProductName,
    required this.baseProductPriceCents,
    this.attendeeName,
    List<ClientSelectedAddon>? selectedAddons,
    Map<String, dynamic>? customFormData,
    this.quantity = 1,
    this.unitPriceAtAddCents,
    this.parentEventProductId,
    this.eventId,
  })  : id = id ?? const Uuid().v4(), // Generate client-side if new before DB
        selectedAddons = selectedAddons ?? [],
        customFormData = customFormData ?? {},
        assert(quantity == 1,
            'ClientCartItem quantity must always be 1 as per design.');

  ClientCartItem copyWith({
    String? id,
    String? cartId,
    String? baseProductId,
    String? baseProductName,
    int? baseProductPriceCents,
    String? attendeeName,
    List<ClientSelectedAddon>? selectedAddons,
    Map<String, dynamic>? customFormData,
    int? quantity,
    int? unitPriceAtAddCents,
    String? parentEventProductId,
    String? eventId,
  }) {
    return ClientCartItem(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      baseProductId: baseProductId ?? this.baseProductId,
      baseProductName: baseProductName ?? this.baseProductName,
      baseProductPriceCents:
          baseProductPriceCents ?? this.baseProductPriceCents,
      attendeeName: attendeeName ?? this.attendeeName,
      selectedAddons: selectedAddons ?? this.selectedAddons,
      customFormData: customFormData ?? this.customFormData,
      quantity: quantity ?? this.quantity,
      unitPriceAtAddCents: unitPriceAtAddCents ?? this.unitPriceAtAddCents,
      parentEventProductId: parentEventProductId ?? this.parentEventProductId,
      eventId: eventId ?? this.eventId,
    );
  }

  factory ClientCartItem.fromJson(Map<String, dynamic> json) =>
      _$ClientCartItemFromJson(json);

  Map<String, dynamic> toJson() => _$ClientCartItemToJson(this);

  /// Calculates the total price for this single item, including its addons.
  int get totalPriceCents {
    return selectedAddons.fold(
      baseProductPriceCents,
      (previousValue, addon) =>
          previousValue + (addon.productPriceCents * addon.quantity),
    );
  }

  @override
  List<Object?> get props => [
        id,
        cartId,
        baseProductId,
        baseProductName,
        baseProductPriceCents,
        attendeeName,
        selectedAddons,
        customFormData,
        quantity,
        unitPriceAtAddCents,
        parentEventProductId,
        eventId,
      ];
}