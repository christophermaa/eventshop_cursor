import 'package:json_annotation/json_annotation.dart';

/// Enum representing the type of a product.
/// Mirrors the `product_type_enum` in the database.
enum ProductTypeEnum {
  @JsonValue('ticket_base')
  ticketBase,
  @JsonValue('ticket_tier')
  ticketTier,
  @JsonValue('addon_activity')
  addonActivity,
  @JsonValue('addon_rental')
  addonRental,
  @JsonValue('addon_service')
  addonService,
  @JsonValue('addon_food_bev')
  addonFoodBev,
  @JsonValue('merchandise_event')
  merchandiseEvent,
  @JsonValue('merchandise_org')
  merchandiseOrg;

  /// Provides a user-friendly display name for the enum.
  String get displayName {
    switch (this) {
      case ProductTypeEnum.ticketBase:
        return 'Standard Ticket';
      case ProductTypeEnum.ticketTier:
        return 'Tiered Ticket';
      case ProductTypeEnum.addonActivity:
        return 'Activity Add-on';
      case ProductTypeEnum.addonRental:
        return 'Rental Add-on';
      case ProductTypeEnum.addonService:
        return 'Service Add-on';
      case ProductTypeEnum.addonFoodBev:
        return 'Food & Beverage';
      case ProductTypeEnum.merchandiseEvent:
        return 'Event Merchandise';
      case ProductTypeEnum.merchandiseOrg:
        return 'Organization Merchandise';
    }
  }

  /// Helper to get the json value for serialization.
  /// This is used by fromString and potentially by json_serializable if configured.
  String toJsonValue() {
    switch (this) {
      case ProductTypeEnum.ticketBase:
        return 'ticket_base';
      case ProductTypeEnum.ticketTier:
        return 'ticket_tier';
      case ProductTypeEnum.addonActivity:
        return 'addon_activity';
      case ProductTypeEnum.addonRental:
        return 'addon_rental';
      case ProductTypeEnum.addonService:
        return 'addon_service';
      case ProductTypeEnum.addonFoodBev:
        return 'addon_food_bev';
      case ProductTypeEnum.merchandiseEvent:
        return 'merchandise_event';
      case ProductTypeEnum.merchandiseOrg:
        return 'merchandise_org';
    }
  }

  /// Creates a ProductTypeEnum from a string value.
  /// Returns null if the string does not match any known type.
  static ProductTypeEnum? fromString(String? value) {
    if (value == null) return null;
    for (ProductTypeEnum type in ProductTypeEnum.values) {
      if (type.toJsonValue() == value) {
        return type;
      }
    }
    return null;
  }
}

/// JsonConverter for handling nullable ProductTypeEnum.
/// This is useful if you need to use this enum with json_serializable
/// for fields that can be null.
class NullableProductTypeEnumConverter implements JsonConverter<ProductTypeEnum?, String?> {
  const NullableProductTypeEnumConverter();

  @override
  ProductTypeEnum? fromJson(String? jsonValue) {
    return ProductTypeEnum.fromString(jsonValue);
  }

  @override
  String? toJson(ProductTypeEnum? object) {
    return object?.toJsonValue();
  }
}
