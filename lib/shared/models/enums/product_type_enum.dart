import 'package:json_annotation/json_annotation.dart';

/// Enum representing the type of a product.
/// Mirrors the `product_type_enum` in the database.
enum ProductTypeEnum {
  @JsonValue('ticket_base')
  ticketBase,
  @JsonValue('ticket_tier')
  ticketTier,
  @JsonValue('addon_event_service')
  addonEventService,
  @JsonValue('addon_activity')
  addonActivity,
  @JsonValue('addon_food_beverage')
  addonFoodBeverage,
  @JsonValue('addon_merchandise')
  addonMerchandise,
  @JsonValue('accommodation_room_type')
  accommodationRoomType,
  @JsonValue('other')
  other;

  /// Provides a user-friendly display name for the enum.
  String get displayName {
    switch (this) {
      case ProductTypeEnum.ticketBase:
        return 'Standard Ticket';
      case ProductTypeEnum.ticketTier:
        return 'Tiered Ticket';
      case ProductTypeEnum.addonEventService:
        return 'Event Service';
      case ProductTypeEnum.addonActivity:
        return 'Activity Add-on';
      case ProductTypeEnum.addonFoodBeverage:
        return 'Food & Beverage';
      case ProductTypeEnum.addonMerchandise:
        return 'Merchandise';
      case ProductTypeEnum.accommodationRoomType:
        return 'Accommodation';
      case ProductTypeEnum.other:
        return 'Other';
      // No default needed as all enum cases are handled
    }
  }

  /// Creates a ProductTypeEnum from a string value.
  /// Returns null if the string does not match any known type.
  static ProductTypeEnum? fromString(String? value) {
    if (value == null) return null;
    for (ProductTypeEnum type in ProductTypeEnum.values) {
      final jsonValue = type.toJsonValue();
      if (jsonValue == value) {
        return type;
      }
    }
    return null;
  }

  /// Helper to get the @JsonValue for an enum case.
  String toJsonValue() {
    switch (this) {
      case ProductTypeEnum.ticketBase:
        return 'ticket_base';
      case ProductTypeEnum.ticketTier:
        return 'ticket_tier';
      case ProductTypeEnum.addonEventService:
        return 'addon_event_service';
      case ProductTypeEnum.addonActivity:
        return 'addon_activity';
      case ProductTypeEnum.addonFoodBeverage:
        return 'addon_food_beverage';
      case ProductTypeEnum.addonMerchandise:
        return 'addon_merchandise';
      case ProductTypeEnum.accommodationRoomType:
        return 'accommodation_room_type';
      case ProductTypeEnum.other:
        return 'other';
    }
  }
}

/// JsonConverter for handling nullable ProductTypeEnum.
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
