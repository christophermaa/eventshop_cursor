import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'client_selected_addon_model.g.dart'; // For json_serializable

@JsonSerializable()
class ClientSelectedAddon extends Equatable {
  @JsonKey(name: 'product_id')
  final String productId;

  @JsonKey(name: 'product_name')
  final String productName;

  @JsonKey(name: 'product_price_cents')
  final int productPriceCents;

  final int quantity;

  const ClientSelectedAddon({
    required this.productId,
    required this.productName,
    required this.productPriceCents,
    required this.quantity,
  });

  ClientSelectedAddon copyWith({
    String? productId,
    String? productName,
    int? productPriceCents,
    int? quantity,
  }) {
    return ClientSelectedAddon(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productPriceCents: productPriceCents ?? this.productPriceCents,
      quantity: quantity ?? this.quantity,
    );
  }

  factory ClientSelectedAddon.fromJson(Map<String, dynamic> json) =>
      _$ClientSelectedAddonFromJson(json);

  Map<String, dynamic> toJson() => _$ClientSelectedAddonToJson(this);

  @override
  List<Object?> get props => [
        productId,
        productName,
        productPriceCents,
        quantity,
      ];
}