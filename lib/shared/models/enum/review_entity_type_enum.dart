/// Types of entities that can be reviewed.
/// Corresponds to the PostgreSQL ENUM type `review_entity_type_enum`.
enum ReviewEntityTypeEnum {
  event,
  organization,
  product;

  static ReviewEntityTypeEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'event': return ReviewEntityTypeEnum.event;
      case 'organization': return ReviewEntityTypeEnum.organization;
      case 'product': return ReviewEntityTypeEnum.product;
      default: return null;
    }
  }

  String toJson() => name;
}
