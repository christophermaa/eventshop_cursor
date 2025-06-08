// lib/features/booking/presentation/bloc/cart_bloc/cart_state.dart
part of 'cart_bloc.dart';

enum CartStatus { initial, loading, loaded, syncing, error }

class CartState extends Equatable {
  final CartStatus status;
  final ClientCart? currentCart;
  final String? errorMessage;

  // Display properties calculated from currentCart
  final int displaySubtotalCents;
  final int displayDiscountAmountCents;
  final int displayTaxAmountCents;
  final int displayGrandTotalCents;

  // Client-side resolved promo details
  final String? resolvedPromoCodeString;
  final String? resolvedPromoCodeDiscountType;
  final num? resolvedPromoCodeDiscountValue;

  // Added VAT Rate for display purposes
  final double vatRate;

  const CartState({
    this.status = CartStatus.initial,
    this.currentCart,
    this.errorMessage,
    this.displaySubtotalCents = 0,
    this.displayDiscountAmountCents = 0,
    this.displayTaxAmountCents = 0,
    this.displayGrandTotalCents = 0,
    this.resolvedPromoCodeString,
    this.resolvedPromoCodeDiscountType,
    this.resolvedPromoCodeDiscountValue,
    this.vatRate = 0.0, // Default VAT rate
  });

  factory CartState.initial() {
    return const CartState(vatRate: 0.0); // Initial VAT rate
  }

  CartState copyWith({
    CartStatus? status,
    ClientCart? currentCart,
    String? errorMessage,
    int? displaySubtotalCents,
    int? displayDiscountAmountCents,
    int? displayTaxAmountCents,
    int? displayGrandTotalCents,
    String? resolvedPromoCodeString,
    String? resolvedPromoCodeDiscountType,
    num? resolvedPromoCodeDiscountValue,
    double? vatRate,
    bool clearErrorMessage = false,
    bool clearResolvedPromoDetails = false,
    bool setNullCurrentCart = false, // Explicitly set currentCart to null
  }) {
    return CartState(
      status: status ?? this.status,
      currentCart: setNullCurrentCart ? null : (currentCart ?? this.currentCart),
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      displaySubtotalCents: displaySubtotalCents ?? this.displaySubtotalCents,
      displayDiscountAmountCents: displayDiscountAmountCents ?? this.displayDiscountAmountCents,
      displayTaxAmountCents: displayTaxAmountCents ?? this.displayTaxAmountCents,
      displayGrandTotalCents: displayGrandTotalCents ?? this.displayGrandTotalCents,
      resolvedPromoCodeString: clearResolvedPromoDetails ? null : resolvedPromoCodeString ?? this.resolvedPromoCodeString,
      resolvedPromoCodeDiscountType: clearResolvedPromoDetails ? null : resolvedPromoCodeDiscountType ?? this.resolvedPromoCodeDiscountType,
      resolvedPromoCodeDiscountValue: clearResolvedPromoDetails ? null : resolvedPromoCodeDiscountValue ?? this.resolvedPromoCodeDiscountValue,
      vatRate: vatRate ?? this.vatRate,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentCart,
        errorMessage,
        displaySubtotalCents,
        displayDiscountAmountCents,
        displayTaxAmountCents,
        displayGrandTotalCents,
        resolvedPromoCodeString,
        resolvedPromoCodeDiscountType,
        resolvedPromoCodeDiscountValue,
        vatRate,
      ];
}