/// Types of entities that can be saved by a user.
/// Corresponds to the PostgreSQL ENUM type `saved_item_entity_type_enum`.
enum SavedItemEntityTypeEnum {
  event,
  product,
  organization;

  static SavedItemEntityTypeEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'event': return SavedItemEntityTypeEnum.event;
      case 'product': return SavedItemEntityTypeEnum.product;
      case 'organization': return SavedItemEntityTypeEnum.organization;
      default: return null;
    }
  }

  String toJson() => name;
}
