// lib/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart
import 'dart:async';
import 'dart:convert'; // For jsonEncode and jsonDecode
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// Actual imports from your project
// Your UserModel
import '../../../../authentication/presentation/bloc/auth_bloc/auth_bloc.dart'; // Your AuthBloc

// Models and Repository for this feature
import '../../../data/models/client_cart_item_model.dart';
import '../../../data/models/client_cart_model.dart';
import '../../../data/repositories/booking_repository.dart'; // Import the actual repository

part 'cart_event.dart';
part 'cart_state.dart';

const String _localCartKey = 'eventShopLocalCart'; // Key for SharedPreferences
const double _platformVatRate = 0.255; // 25.5% VAT for MVP

class CartBloc extends Bloc<CartEvent, CartState> {
  final BookingRepository _bookingRepository;
  final AuthBloc _authBloc;
  final SharedPreferences _sharedPreferences;
  StreamSubscription<AuthState>? _authSubscription;

  ClientCart? _currentlyLoadedLocalCart; // To hold local cart for potential merge

  CartBloc({
    required BookingRepository bookingRepository,
    required AuthBloc authBloc,
    required SharedPreferences sharedPreferences,
  })  : _bookingRepository = bookingRepository,
        _authBloc = authBloc,
        _sharedPreferences = sharedPreferences,
        super(CartState.initial()) {
    on<LoadCartRequested>(_onLoadCartRequested);
    on<_LocalCartLoaded>(_onLocalCartLoaded);
    on<MergeLocalCartToServerRequested>(_onMergeLocalCartToServerRequested);
    on<AddItemToCartRequested>(_onAddItemToCartRequested);
    on<AddMultipleItemsToCartRequested>(_onAddMultipleItemsToCartRequested);
    on<UpdateItemInCartRequested>(_onUpdateItemInCartRequested);
    on<RemoveItemFromCartRequested>(_onRemoveItemFromCartRequested);
    on<ApplyPromoCodeRequested>(_onApplyPromoCodeRequested);
    on<RemovePromoCodeRequested>(_onRemovePromoCodeRequested);
    on<ClearCartRequested>(_onClearCartRequested);
    on<_RecalculateCartTotals>(_onRecalculateCartTotals);

    _authSubscription = _authBloc.stream.listen((authState) {
      final previousCartStatus = state.status; // Store previous status to avoid unnecessary loading if already loaded

      if (authState.status == AuthStatus.authenticated || authState.status == AuthStatus.needsOnboarding) {
        if (_currentlyLoadedLocalCart != null && _currentlyLoadedLocalCart!.items.isNotEmpty) {
          add(MergeLocalCartToServerRequested(localCartToMerge: _currentlyLoadedLocalCart!));
          // _currentlyLoadedLocalCart will be cleared after merge attempt
        } else if (previousCartStatus != CartStatus.loading && previousCartStatus != CartStatus.syncing) {
          // Avoid reloading if a cart operation is already in progress for an authenticated user
          add(const LoadCartRequested());
        }
      } else if (authState.status == AuthStatus.unauthenticated) {
        // User logged out or was never logged in
        if (previousCartStatus != CartStatus.loading) {
          add(const LoadCartRequested()); // Load local cart
        }
      } else if (authState.status == AuthStatus.unknown) {
         emit(CartState.initial().copyWith(status: CartStatus.loading));
      }
    });

    // Initial load based on current auth state when BLoC is created
    // This ensures cart is loaded if app starts and user is already logged in/out
    if (_authBloc.state.status != AuthStatus.unknown) { // Avoid loading if auth is still resolving
        add(const LoadCartRequested());
    }
  }

  @override
  Future<void> close() {
    _authSubscription?.cancel();
    return super.close();
  }

  // --- SharedPreferences Helper Methods ---
  Future<void> _saveCartToLocal(ClientCart? cart) async {
    if (cart == null || cart.items.isEmpty) {
      await _sharedPreferences.remove(_localCartKey);
      print("CartBloc: Local cart cleared from SharedPreferences.");
      return;
    }
    try {
      final cartJson = jsonEncode(cart.toJson());
      await _sharedPreferences.setString(_localCartKey, cartJson);
      print("CartBloc: Cart saved to SharedPreferences: ${cart.items.length} items.");
    } catch (e) {
      print("CartBloc: Error saving cart to local: $e");
    }
  }

  ClientCart? _loadCartFromLocalSync() {
    try {
      final cartJson = _sharedPreferences.getString(_localCartKey);
      if (cartJson != null) {
        print("CartBloc: Local cart loaded from SharedPreferences.");
        return ClientCart.fromJson(jsonDecode(cartJson));
      }
      print("CartBloc: No local cart found in SharedPreferences.");
    } catch (e) {
      print("CartBloc: Error loading cart from local: $e");
      _sharedPreferences.remove(_localCartKey);
    }
    return null;
  }

  // --- Event Handlers ---

  Future<void> _onLoadCartRequested(
    LoadCartRequested event,
    Emitter<CartState> emit,
  ) async {
    // Avoid re-loading if already loading/syncing unless it's the initial load for a new auth state
    if (state.status == CartStatus.loading || state.status == CartStatus.syncing) {
        bool isDifferentAuthContext = (_authBloc.state.status == AuthStatus.authenticated && state.currentCart?.profileId != _authBloc.state.user.id) ||
                                    (_authBloc.state.status == AuthStatus.unauthenticated && state.currentCart?.profileId != null);
        if (!isDifferentAuthContext && state.status != CartStatus.initial) return;
    }

    emit(state.copyWith(status: CartStatus.loading, clearErrorMessage: true));
    final currentAuthState = _authBloc.state;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      try {
        print("CartBloc: Loading server cart for user ${currentAuthState.user.id}");
        final serverCart = await _bookingRepository.getActiveUserCart(userId: currentAuthState.user.id);
        emit(state.copyWith(status: CartStatus.loaded, currentCart: serverCart));
        add(_RecalculateCartTotals(cart: serverCart));
        _currentlyLoadedLocalCart = null; // Server cart is now the source of truth
      } catch (e) {
        print("CartBloc: Error loading server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
      }
    } else { // Unauthenticated or Unknown
      print("CartBloc: Loading local cart.");
      final localCart = _loadCartFromLocalSync();
      _currentlyLoadedLocalCart = localCart;
      add(_LocalCartLoaded(localCart: localCart)); // Triggers _onLocalCartLoaded
    }
  }

  void _onLocalCartLoaded(_LocalCartLoaded event, Emitter<CartState> emit){
    print("CartBloc: Local cart processed, items: ${event.localCart?.items.length ?? 0}");
    emit(state.copyWith(status: CartStatus.loaded, currentCart: event.localCart));
    add(_RecalculateCartTotals(cart: event.localCart));
  }

  Future<void> _onMergeLocalCartToServerRequested(
    MergeLocalCartToServerRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;
    if (!(currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding)) {
        add(const LoadCartRequested());
        return;
    }
    emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true));
    print("CartBloc: Attempting to merge local cart for user ${currentAuthState.user.id}. Local items: ${event.localCartToMerge.items.length}");

    try {
        // Using the placeholder merge strategy from BookingRepository
        final serverCart = await _bookingRepository.mergeCartItemsToServer(
          userId: currentAuthState.user.id,
          localItems: event.localCartToMerge.items,
        );
        
        await _saveCartToLocal(null); // Clear local cart after successful merge attempt
        _currentlyLoadedLocalCart = null;
        print("CartBloc: Merge placeholder complete. Local cart cleared. Loading final server cart.");

        emit(state.copyWith(status: CartStatus.loaded, currentCart: serverCart));
        add(_RecalculateCartTotals(cart: serverCart));

    } catch (e) {
        print("CartBloc: Error merging cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: "Failed to merge cart: ${e.toString()}"));
        // Fallback: load the current server cart, local cart might still exist for next login.
        add(const LoadCartRequested());
    }
  }

  Future<void> _onAddItemToCartRequested(
    AddItemToCartRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;
    final configuredItem = event.configuredItem;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) return; // Prevent rapid server calls
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true));
      try {
        final addonsJsonMap = configuredItem.selectedAddons
            .map((addon) => {'productId': addon.productId, 'quantity': addon.quantity})
            .toList();
        
        print("CartBloc: Adding item to server cart for user ${currentAuthState.user.id}");
        await _bookingRepository.upsertCartItem(
          userId: currentAuthState.user.id,
          cartId: state.currentCart?.id, // Pass current server cart ID
          baseProductId: configuredItem.baseProductId,
          attendeeName: configuredItem.attendeeName,
          selectedAddonsJsonMap: addonsJsonMap,
          customFormDataJsonMap: configuredItem.customFormData,
        );
        add(const LoadCartRequested()); // Refresh server cart
      } catch (e) {
        print("CartBloc: Error adding item to server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested()); 
      }
    } else { // Unauthenticated - Update local cart
      print("CartBloc: Adding item to local cart.");
      ClientCart updatedLocalCart = state.currentCart ?? ClientCart(id: const Uuid().v4(), profileId: null);
      final newItemWithId = configuredItem.id.isEmpty 
          ? configuredItem.copyWith(id: const Uuid().v4()) 
          : configuredItem;

      updatedLocalCart = updatedLocalCart.copyWith(
        items: List.from(updatedLocalCart.items)..add(newItemWithId),
        lastUpdatedAt: DateTime.now()
      );
      await _saveCartToLocal(updatedLocalCart);
      _currentlyLoadedLocalCart = updatedLocalCart; // Keep local ref updated
      emit(state.copyWith(status: CartStatus.loaded, currentCart: updatedLocalCart));
      add(_RecalculateCartTotals(cart: updatedLocalCart));
    }
  }

  Future<void> _onAddMultipleItemsToCartRequested(
    AddMultipleItemsToCartRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;
    final itemsToAdd = event.itemsToAdd;

    if (itemsToAdd.isEmpty) return;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) {
        // If already syncing, perhaps queue this or log a warning. For now, we'll let it proceed
        // but this could be an area for refinement if rapid multi-adds cause issues.
        print("CartBloc: Warning - AddMultipleItemsToCartRequested received while already syncing.");
      }
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true));
      int successCount = 0;
      List<String> errorMessages = [];

      try {
        for (final configuredItem in itemsToAdd) {
          try {
            final addonsJsonMap = configuredItem.selectedAddons
                .map((addon) => {'productId': addon.productId, 'quantity': addon.quantity})
                .toList();
            
            print("CartBloc: Adding item (batch) to server cart for user ${currentAuthState.user.id}: ${configuredItem.baseProductName}");
            await _bookingRepository.upsertCartItem(
              userId: currentAuthState.user.id,
              cartId: state.currentCart?.id, // Still pass current cart ID, RPC handles find/create logic
              baseProductId: configuredItem.baseProductId,
              attendeeName: configuredItem.attendeeName,
              selectedAddonsJsonMap: addonsJsonMap,
              customFormDataJsonMap: configuredItem.customFormData,
              // existingCartItemId is null for new items
            );
            successCount++;
          } catch (e) {
            print("CartBloc: Error adding one item (batch) to server cart: $e");
            errorMessages.add("Failed to add ${configuredItem.baseProductName}: ${e.toString()}");
          }
        }

        if (errorMessages.isNotEmpty) {
          // Partial success or total failure
          emit(state.copyWith(status: CartStatus.error, errorMessage: "Partial success adding items. Errors: ${errorMessages.join('; ')}"));
        } else {
          // All items attempted (possibly successfully, errors handled per item)
          // Emit loaded to clear 'syncing' status before the actual refresh via LoadCartRequested
          emit(state.copyWith(status: CartStatus.loaded, currentCart: state.currentCart /* Retain current cart data temporarily */));
        }
        add(const LoadCartRequested()); // Now LoadCartRequested should proceed
        print("CartBloc: Batch add complete. $successCount of ${itemsToAdd.length} items attempted. LoadCartRequested dispatched.");

      } catch (e) { // Catch-all for unexpected errors during the loop itself (though individual item errors are caught above)
        print("CartBloc: Unexpected error during batch add to server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested()); // Still try to load to get a consistent state
      }
    } else { // Unauthenticated - Update local cart
      print("CartBloc: Adding multiple items to local cart.");
      ClientCart updatedLocalCart = state.currentCart ?? ClientCart(id: const Uuid().v4(), profileId: null);
      List<ClientCartItem> newItemsList = List.from(updatedLocalCart.items);

      for (final configuredItem in itemsToAdd) {
        final newItemWithId = configuredItem.id.isEmpty 
            ? configuredItem.copyWith(id: const Uuid().v4()) 
            : configuredItem;
        newItemsList.add(newItemWithId);
      }
      
      updatedLocalCart = updatedLocalCart.copyWith(
        items: newItemsList,
        lastUpdatedAt: DateTime.now()
      );
      await _saveCartToLocal(updatedLocalCart);
      _currentlyLoadedLocalCart = updatedLocalCart; // Keep local ref updated
      emit(state.copyWith(status: CartStatus.loaded, currentCart: updatedLocalCart));
      add(_RecalculateCartTotals(cart: updatedLocalCart));
      print("CartBloc: Batch add to local cart complete. Total items: ${updatedLocalCart.items.length}");
    }
  }

  Future<void> _onUpdateItemInCartRequested(
    UpdateItemInCartRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;
    final itemToUpdate = event.itemToUpdate;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) return;
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true));
      try {
        final addonsJsonMap = itemToUpdate.selectedAddons
            .map((addon) => {'productId': addon.productId, 'quantity': addon.quantity})
            .toList();
        print("CartBloc: Updating item in server cart for user ${currentAuthState.user.id}, item ${itemToUpdate.id}");
        await _bookingRepository.upsertCartItem(
          userId: currentAuthState.user.id,
          cartId: state.currentCart?.id,
          baseProductId: itemToUpdate.baseProductId,
          attendeeName: itemToUpdate.attendeeName,
          selectedAddonsJsonMap: addonsJsonMap,
          customFormDataJsonMap: itemToUpdate.customFormData,
          existingCartItemId: itemToUpdate.id,
        );
        add(const LoadCartRequested());
      } catch (e) {
        print("CartBloc: Error updating item in server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested());
      }
    } else { // Unauthenticated - Update local cart
      print("CartBloc: Updating item in local cart, item ${itemToUpdate.id}");
      ClientCart? currentLocalCart = state.currentCart;
      if (currentLocalCart == null) {
          emit(state.copyWith(status: CartStatus.error, errorMessage: "Cannot update item: local cart not found."));
          return;
      }
      final itemIndex = currentLocalCart.items.indexWhere((item) => item.id == itemToUpdate.id);
      if (itemIndex != -1) {
        List<ClientCartItem> updatedItems = List.from(currentLocalCart.items);
        updatedItems[itemIndex] = itemToUpdate;
        final updatedCart = currentLocalCart.copyWith(items: updatedItems, lastUpdatedAt: DateTime.now());
        await _saveCartToLocal(updatedCart);
        _currentlyLoadedLocalCart = updatedCart;
        emit(state.copyWith(status: CartStatus.loaded, currentCart: updatedCart));
        add(_RecalculateCartTotals(cart: updatedCart));
      } else {
          emit(state.copyWith(status: CartStatus.error, errorMessage: "Cannot update item: item not found in local cart."));
      }
    }
  }

  Future<void> _onRemoveItemFromCartRequested(
    RemoveItemFromCartRequested event,
    Emitter<CartState> emit,
  ) async {
     final currentAuthState = _authBloc.state;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) return;
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true));
      final currentCart = state.currentCart;
      if (currentCart == null) {
         emit(state.copyWith(status: CartStatus.error, errorMessage: "Cannot remove item: active server cart ID missing."));
         add(const LoadCartRequested());
         return;
      }
      try {
        print("CartBloc: Removing item from server cart for user ${currentAuthState.user.id}, item ${event.cartItemId}");
        await _bookingRepository.removeCartItem(
          userId: currentAuthState.user.id,
          cartId: currentCart.id, // Ensured currentCart is defined in scope now
          cartItemId: event.cartItemId,
        );
        add(const LoadCartRequested());
      } catch (e) {
        print("CartBloc: Error removing item from server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested());
      }
    } else { // Unauthenticated - Update local cart
      print("CartBloc: Removing item from local cart, item ${event.cartItemId}");
      ClientCart? currentLocalCart = state.currentCart;
      if (currentLocalCart != null) {
        final updatedItems = currentLocalCart.items.where((item) => item.id != event.cartItemId).toList();
        ClientCart? updatedCart = updatedItems.isEmpty ? null : currentLocalCart.copyWith(items: updatedItems, lastUpdatedAt: DateTime.now());
        
        await _saveCartToLocal(updatedCart);
        _currentlyLoadedLocalCart = updatedCart;
        emit(state.copyWith(status: CartStatus.loaded, currentCart: updatedCart, setNullCurrentCart: updatedCart == null));
        add(_RecalculateCartTotals(cart: updatedCart));
      }
    }
  }

  Future<void> _onApplyPromoCodeRequested(
    ApplyPromoCodeRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) return;
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true, clearResolvedPromoDetails: true));
      final currentCart = state.currentCart;
       if (currentCart == null) {
         emit(state.copyWith(status: CartStatus.error, errorMessage: "Cannot apply promo: active server cart ID missing."));
         add(const LoadCartRequested());
         return;
      }
      try {
        print("CartBloc: Applying promo '${event.promoCodeText}' to server cart for user ${currentAuthState.user.id}");
        final updatedCart = await _bookingRepository.applyPromoCodeToCart(
          userId: currentAuthState.user.id,
          cartId: currentCart.id,
          promoCodeText: event.promoCodeText,
        );
        // Placeholder promo details for UI and recalculation
        String? promoString = event.promoCodeText; // Use the entered code, can be nulled if invalid
        String? promoType = "PERCENTAGE"; // Placeholder type, can be nulled if invalid
        int? promoValue = 10; // Example value (e.g., 10 for 10%), can be nulled if invalid

        if (updatedCart == null) {
          // Case 1: The promo code application process failed to return a cart (e.g., repository error)
          emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: "Failed to process promo code. Please try again.", // Generic message for this case
            clearResolvedPromoDetails: true,
          ));
          add(_RecalculateCartTotals(cart: state.currentCart!)); 
        } else if (updatedCart.appliedPromoCodeId == null) {
          // Case 2: Cart returned, but promo code was not applied (invalid, expired, etc.)
          emit(state.copyWith(
            status: CartStatus.error,
            errorMessage: "The promo code '${event.promoCodeText}' is invalid or could not be applied.",
            clearResolvedPromoDetails: true,
          ));
          // Recalculate with the cart returned by the apply attempt, which might be same as original or slightly modified
          // but without the promo. Or, stick to state.currentCart! if we want to ensure no other changes sneak in.
          // For now, using updatedCart as it's the result of the operation.
          add(_RecalculateCartTotals(cart: updatedCart)); 
        } else {
          // Case 3: Promo applied successfully
          emit(state.copyWith(
            status: CartStatus.loaded,
            resolvedPromoCodeString: promoString, // Use the fetched/simulated details
            resolvedPromoCodeDiscountType: promoType,
            resolvedPromoCodeDiscountValue: promoValue,
            clearErrorMessage: true // Clear previous errors
          ));
        }
        add(_RecalculateCartTotals(cart: updatedCart));
      } catch (e) {
        print("CartBloc: Error applying promo to server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested()); // Re-fetch to ensure consistency
      }
    } else { 
      print("CartBloc: Promo code application attempted for unauthenticated user (local cart). Feature not fully supported locally.");
      emit(state.copyWith(
          status: CartStatus.loaded, // Keep status loaded
          errorMessage: "Please log in to apply promotional codes."
      ));
      // No change to local cart for promo codes in this MVP phase for unauth users
      add(_RecalculateCartTotals(cart: state.currentCart));
    }
  }

  Future<void> _onRemovePromoCodeRequested(
    RemovePromoCodeRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;
    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) return;
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true, clearResolvedPromoDetails: true));
      final currentCart = state.currentCart;
      if (currentCart == null || currentCart.appliedPromoCodeId == null) {
         emit(state.copyWith(status: CartStatus.loaded)); 
         add(_RecalculateCartTotals(cart: state.currentCart));
         return;
      }
      try {
        print("CartBloc: Removing promo from server cart for user ${currentAuthState.user.id}");
        final updatedCart = await _bookingRepository.removePromoCodeFromCart(
          userId: currentAuthState.user.id,
          cartId: currentCart.id,
        );
        emit(state.copyWith(status: CartStatus.loaded, currentCart: updatedCart, clearResolvedPromoDetails: true));
        add(_RecalculateCartTotals(cart: updatedCart));
      } catch (e) {
        print("CartBloc: Error removing promo from server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested());
      }
    } else { 
       print("CartBloc: Removing promo from local cart (no server interaction).");
       ClientCart? currentLocalCart = state.currentCart;
      if (currentLocalCart != null) {
        // For local, we assume appliedPromoCodeId was just a client-side concept or from a previous load
        final updatedCart = currentLocalCart.copyWith(clearAppliedPromoCodeId: true, lastUpdatedAt: DateTime.now());
         await _saveCartToLocal(updatedCart);
        _currentlyLoadedLocalCart = updatedCart;
        emit(state.copyWith(status: CartStatus.loaded, currentCart: updatedCart, clearResolvedPromoDetails: true));
        add(_RecalculateCartTotals(cart: updatedCart));
      }
    }
  }

  Future<void> _onClearCartRequested(
    ClearCartRequested event,
    Emitter<CartState> emit,
  ) async {
    final currentAuthState = _authBloc.state;

    if (currentAuthState.status == AuthStatus.authenticated || currentAuthState.status == AuthStatus.needsOnboarding) {
      if (state.status == CartStatus.syncing) return;
      emit(state.copyWith(status: CartStatus.syncing, clearErrorMessage: true));
      final currentCart = state.currentCart;
      if (currentCart == null) {
         emit(state.copyWith(status: CartStatus.loaded, setNullCurrentCart: true, clearResolvedPromoDetails: true));
         add(_RecalculateCartTotals(cart: null));
         return;
      }
      try {
        print("CartBloc: Clearing server cart for user ${currentAuthState.user.id}");
        await _bookingRepository.clearUserCart(
          userId: currentAuthState.user.id,
          cartId: currentCart.id, // Ensured currentCart is defined in scope now
        );
        emit(state.copyWith(status: CartStatus.loaded, setNullCurrentCart: true, clearResolvedPromoDetails: true));
        add(_RecalculateCartTotals(cart: null));
      } catch (e) {
        print("CartBloc: Error clearing server cart: $e");
        emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
        add(const LoadCartRequested());
      }
    } else { // Unauthenticated - Clear local cart
      print("CartBloc: Clearing local cart.");
      await _saveCartToLocal(null);
      _currentlyLoadedLocalCart = null;
      // Emit initial state but mark as loaded to signify operation completion
      emit(CartState.initial().copyWith(status: CartStatus.loaded));
    }
  }

  void _onRecalculateCartTotals(
    _RecalculateCartTotals event,
    Emitter<CartState> emit,
  ) {
    final cart = event.cart ?? state.currentCart;
    print("CartBloc: Recalculating totals for cart: ${cart?.id}, items: ${cart?.items.length ?? 0}");

    if (cart == null || cart.items.isEmpty) {
      emit(state.copyWith(
        displaySubtotalCents: 0,
        displayDiscountAmountCents: 0,
        displayTaxAmountCents: 0,
        displayGrandTotalCents: 0,
        vatRate: _platformVatRate, // Pass VAT rate
        currentCart: cart,
        status: state.status == CartStatus.initial ? CartStatus.loaded : state.status, // Ensure not stuck in initial
        clearResolvedPromoDetails: true, // No cart, no promo
      ));
      return;
    }

    int subtotal = 0;
    for (var item in cart.items) {
      // RPC returns current price in baseProductPriceCents
      subtotal += item.baseProductPriceCents * item.quantity; // quantity is always 1
      for (var addon in item.selectedAddons) {
        subtotal += addon.productPriceCents * addon.quantity;
      }
    }

    int discount = 0;
    // Server is authoritative for discount. Client-side calculation here is for display estimation.
    // TODO: Fetch promo details (type, value) from a PromoRepository using cart.appliedPromoCodeId
    // and populate state.resolvedPromoCode... fields. Then use those here.
    if (cart.appliedPromoCodeId != null) {
        if (state.resolvedPromoCodeDiscountType == 'percentage' && state.resolvedPromoCodeDiscountValue != null) {
            discount = (subtotal * (state.resolvedPromoCodeDiscountValue! / 100.0)).round();
        } else if (state.resolvedPromoCodeDiscountType != null && state.resolvedPromoCodeDiscountType!.startsWith('fixed_amount') && state.resolvedPromoCodeDiscountValue != null) {
            discount = (state.resolvedPromoCodeDiscountValue! * 100).round(); // Assuming fixed value is in currency units
        } else {
            // If details aren't resolved, we can't accurately calculate client-side discount.
            // For MVP, server will apply it. We can show 0 here or a placeholder if needed.
            // For now, assume 0 if details not present, server is truth.
        }
    }
     if (discount > subtotal) discount = subtotal; // Discount cannot exceed subtotal


    int taxBase = subtotal - discount;
    if (taxBase < 0) taxBase = 0;
    int tax = (taxBase * _platformVatRate).round();


    int grandTotal = subtotal - discount + tax;
    if (grandTotal < 0) grandTotal = 0;

    print("CartBloc: Totals: Subtotal=$subtotal, Discount=$discount, Tax=$tax, GrandTotal=$grandTotal");

    emit(state.copyWith(
      displaySubtotalCents: subtotal,
      displayDiscountAmountCents: discount,
      displayTaxAmountCents: tax,
      displayGrandTotalCents: grandTotal,
      vatRate: _platformVatRate, // Pass VAT rate
      currentCart: cart,
      clearResolvedPromoDetails: cart.appliedPromoCodeId == null && state.resolvedPromoCodeString != null,
    ));
  }
}
