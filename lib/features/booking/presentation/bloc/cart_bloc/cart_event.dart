// lib/features/booking/presentation/bloc/cart_bloc/cart_event.dart
part of 'cart_bloc.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered to load the user's cart.
/// Behavior depends on auth state (server vs. local).
class LoadCartRequested extends CartEvent {
  const LoadCartRequested();
}

/// Internal event to signify local cart has been loaded from SharedPreferences.
class _LocalCartLoaded extends CartEvent {
  final ClientCart? localCart;
  const _LocalCartLoaded({this.localCart});

  @override
  List<Object?> get props => [localCart];
}

/// Triggered when an authenticated user might have a local cart to merge.
class MergeLocalCartToServerRequested extends CartEvent {
  final ClientCart localCartToMerge;
  const MergeLocalCartToServerRequested({required this.localCartToMerge});

   @override
  List<Object?> get props => [localCartToMerge];
}


/// Triggered when a fully configured item (base product + addons) is to be added.
class AddMultipleItemsToCartRequested extends CartEvent {
  final List<ClientCartItem> itemsToAdd;

  const AddMultipleItemsToCartRequested({required this.itemsToAdd});

  @override
  List<Object> get props => [itemsToAdd];
}

class AddItemToCartRequested extends CartEvent {
  final ClientCartItem configuredItem;
  const AddItemToCartRequested({required this.configuredItem});

  @override
  List<Object?> get props => [configuredItem];
}

/// Triggered when an existing cart item's configuration is updated.
class UpdateItemInCartRequested extends CartEvent {
  final ClientCartItem itemToUpdate;
  const UpdateItemInCartRequested({required this.itemToUpdate});

  @override
  List<Object?> get props => [itemToUpdate];
}

/// Triggered to remove an item from the cart.
class RemoveItemFromCartRequested extends CartEvent {
  final String cartItemId;
  const RemoveItemFromCartRequested({required this.cartItemId});

  @override
  List<Object?> get props => [cartItemId];
}

/// Triggered to apply a promotional code to the cart.
class ApplyPromoCodeRequested extends CartEvent {
  final String promoCodeText;
  const ApplyPromoCodeRequested({required this.promoCodeText});

  @override
  List<Object?> get props => [promoCodeText];
}

/// Triggered to remove any applied promotional code from the cart.
class RemovePromoCodeRequested extends CartEvent {
  const RemovePromoCodeRequested();
}

/// Triggered to clear all items from the cart (local or server based on auth).
class ClearCartRequested extends CartEvent {
  const ClearCartRequested();
}

/// Internal event to trigger recalculation of cart display totals.
class _RecalculateCartTotals extends CartEvent {
  final ClientCart? cart; // Pass the cart to recalculate based on
  const _RecalculateCartTotals({this.cart});

   @override
  List<Object?> get props => [cart];
}