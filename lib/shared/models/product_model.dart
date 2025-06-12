import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

/// Represents a sellable product (ticket, add-on, merchandise, etc) as defined in the `products` table.
@JsonSerializable(explicitToJson: true)
class ProductModel extends Equatable {
  /// Unique product ID (UUID)
  final String id;

  /// Event ID this product belongs to (nullable for org-wide products)
  @JsonKey(name: 'event_id')
  final String? eventId;

  /// Organization ID
  @JsonKey(name: 'organization_id')
  final String organizationId;

  /// Product name
  final String name;

  /// Product description (HTML, nullable)
  @JsonKey(name: 'description_html')
  final String? descriptionHtml;

  /// Product type (see ProductTypeEnum)
  final ProductTypeEnum type;

  /// Parent product ID (for variations/bundles, nullable)
  @JsonKey(name: 'parent_product_id')
  final String? parentProductId;

  /// Price in cents
  @JsonKey(name: 'unit_price_cents')
  final int unitPriceCents;

  /// ISO currency code (e.g., EUR)
  final String currency;

  /// Total quantity available (nullable)
  @JsonKey(name: 'total_quantity_available')
  final int? totalQuantityAvailable;

  /// Remaining quantity (nullable)
  @JsonKey(name: 'remaining_quantity')
  final int? remainingQuantity;

  /// Max allowed per order (nullable)
  @JsonKey(name: 'max_per_order')
  final int? maxPerOrder;

  /// Min required per order (nullable)
  @JsonKey(name: 'min_per_order')
  final int? minPerOrder;

  /// Sale start datetime (nullable)
  @JsonKey(name: 'sale_start_datetime')
  final DateTime? saleStartDatetime;

  /// Sale end datetime (nullable)
  @JsonKey(name: 'sale_end_datetime')
  final DateTime? saleEndDatetime;

  /// Is this product taxable?
  @JsonKey(name: 'is_taxable')
  final bool isTaxable;

  /// Tax code ID (nullable)
  @JsonKey(name: 'tax_code_id')
  final String? taxCodeId;

  /// Does this product require an event ticket?
  @JsonKey(name: 'requires_event_ticket')
  final bool requiresEventTicket;

  /// Requires separate verification QR?
  @JsonKey(name: 'requires_separate_verification_qr')
  final bool requiresSeparateVerificationQr;

  /// Is this a standalone product?
  @JsonKey(name: 'is_standalone')
  final bool isStandalone;

  /// Is this product active?
  @JsonKey(name: 'is_active')
  final bool isActive;

  /// Display order (for custom sorting)
  @JsonKey(name: 'display_order')
  final int displayOrder;

  /// Product image URL (nullable)
  @JsonKey(name: 'image_url')
  final String? imageUrl;

  /// Flexible metadata (type-specific, nullable)
  final Map<String, dynamic>? metadata;

  /// Created at timestamp
  @JsonKey(name: 'created_at')
  final DateTime createdAt;

  /// Updated at timestamp
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  /// Main constructor for ProductModel
  const ProductModel({
    required this.id,
    required this.eventId,
    required this.organizationId,
    required this.name,
    required this.descriptionHtml,
    required this.type,
    required this.parentProductId,
    required this.unitPriceCents,
    required this.currency,
    required this.totalQuantityAvailable,
    required this.remainingQuantity,
    required this.maxPerOrder,
    required this.minPerOrder,
    required this.saleStartDatetime,
    required this.saleEndDatetime,
    required this.isTaxable,
    required this.taxCodeId,
    required this.requiresEventTicket,
    required this.requiresSeparateVerificationQr,
    required this.isStandalone,
    required this.isActive,
    required this.displayOrder,
    required this.imageUrl,
    required this.metadata,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a ProductModel from JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) => _$ProductModelFromJson(json);

  /// Converts this ProductModel to JSON
  Map<String, dynamic> toJson() => _$ProductModelToJson(this);

  /// Returns a copy with optional overrides
  ProductModel copyWith({
    String? id,
    String? eventId,
    String? organizationId,
    String? name,
    String? descriptionHtml,
    ProductTypeEnum? type,
    String? parentProductId,
    int? unitPriceCents,
    String? currency,
    int? totalQuantityAvailable,
    int? remainingQuantity,
    int? maxPerOrder,
    int? minPerOrder,
    DateTime? saleStartDatetime,
    DateTime? saleEndDatetime,
    bool? isTaxable,
    String? taxCodeId,
    bool? requiresEventTicket,
    bool? requiresSeparateVerificationQr,
    bool? isStandalone,
    bool? isActive,
    int? displayOrder,
    String? imageUrl,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      organizationId: organizationId ?? this.organizationId,
      name: name ?? this.name,
      descriptionHtml: descriptionHtml ?? this.descriptionHtml,
      type: type ?? this.type,
      parentProductId: parentProductId ?? this.parentProductId,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      currency: currency ?? this.currency,
      totalQuantityAvailable: totalQuantityAvailable ?? this.totalQuantityAvailable,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      maxPerOrder: maxPerOrder ?? this.maxPerOrder,
      minPerOrder: minPerOrder ?? this.minPerOrder,
      saleStartDatetime: saleStartDatetime ?? this.saleStartDatetime,
      saleEndDatetime: saleEndDatetime ?? this.saleEndDatetime,
      isTaxable: isTaxable ?? this.isTaxable,
      taxCodeId: taxCodeId ?? this.taxCodeId,
      requiresEventTicket: requiresEventTicket ?? this.requiresEventTicket,
      requiresSeparateVerificationQr: requiresSeparateVerificationQr ?? this.requiresSeparateVerificationQr,
      isStandalone: isStandalone ?? this.isStandalone,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
      imageUrl: imageUrl ?? this.imageUrl,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    eventId,
    organizationId,
    name,
    descriptionHtml,
    type,
    parentProductId,
    unitPriceCents,
    currency,
    totalQuantityAvailable,
    remainingQuantity,
    maxPerOrder,
    minPerOrder,
    saleStartDatetime,
    saleEndDatetime,
    isTaxable,
    taxCodeId,
    requiresEventTicket,
    requiresSeparateVerificationQr,
    isStandalone,
    isActive,
    displayOrder,
    imageUrl,
    metadata,
    createdAt,
    updatedAt,
  ];
}