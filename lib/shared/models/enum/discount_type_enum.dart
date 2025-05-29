/// Types of discounts that can be applied.
/// Corresponds to the PostgreSQL ENUM type `discount_type_enum`.
enum DiscountTypeEnum {
  percentage,
  fixedAmountCart,
  fixedAmountItem;

  static DiscountTypeEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'percentage': return DiscountTypeEnum.percentage;
      case 'fixed_amount_cart': return DiscountTypeEnum.fixedAmountCart;
      case 'fixed_amount_item': return DiscountTypeEnum.fixedAmountItem;
      default: return null;
    }
  }

  String toJson() {
    switch (this) {
      case DiscountTypeEnum.fixedAmountCart: return 'fixed_amount_cart';
      case DiscountTypeEnum.fixedAmountItem: return 'fixed_amount_item';
      default: return name;
    }
  }
}
