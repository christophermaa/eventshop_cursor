/// Defines how a discount is applied.
/// Corresponds to the PostgreSQL ENUM type `discount_application_enum`.
enum DiscountApplicationEnum {
  allProducts,
  specificProducts,
  specificEventTickets,
  orderTotal,
  specificCategories;

  static DiscountApplicationEnum? fromString(String? value) {
    if (value == null) return null;
    switch (value.toLowerCase()) {
      case 'all_products': return DiscountApplicationEnum.allProducts;
      case 'specific_products': return DiscountApplicationEnum.specificProducts;
      case 'specific_event_tickets': return DiscountApplicationEnum.specificEventTickets;
      case 'order_total': return DiscountApplicationEnum.orderTotal;
      case 'specific_categories': return DiscountApplicationEnum.specificCategories;
      default: return null;
    }
  }

  String toJson() {
    switch (this) {
      case DiscountApplicationEnum.allProducts: return 'all_products';
      case DiscountApplicationEnum.specificProducts: return 'specific_products';
      case DiscountApplicationEnum.specificEventTickets: return 'specific_event_tickets';
      case DiscountApplicationEnum.orderTotal: return 'order_total';
      case DiscountApplicationEnum.specificCategories: return 'specific_categories';
    }
  }
}
