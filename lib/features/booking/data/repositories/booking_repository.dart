// lib/features/booking/data/repositories/booking_repository.dart

import 'package:supabase_flutter/supabase_flutter.dart'; // Supabase client
import '../../../../core/error_handling/app_exception.dart'; // Your custom exceptions (optional)
import '../models/client_cart_item_model.dart';
import '../models/client_cart_model.dart';
// TODO: Import PromoCodeDetails model if you create one for fetching promo details

/// Abstract interface for booking and cart related operations.
/// This layer communicates with the backend (Supabase RPCs and Edge Functions).
abstract class BookingRepository {
  /// Fetches the active cart for the given [userId] from the server.
  Future<ClientCart?> getActiveUserCart({required String userId});

  /// Adds or updates an item in the user's server cart.
  /// If [existingCartItemId] is provided, it updates that item; otherwise, adds a new one.
  /// [selectedAddonsJsonMap] should be a list of maps like `[{'productId': 'uuid', 'quantity': 1}]`.
  /// [customFormDataJsonMap] is a map like `{'fieldDefId': 'value'}`.
  Future<ClientCartItem?> upsertCartItem({
    required String userId,
    String? cartId, // The ID of the user's active cart (user_carts.id)
    required String baseProductId,
    String? attendeeName,
    List<Map<String, dynamic>>? selectedAddonsJsonMap,
    Map<String, dynamic>? customFormDataJsonMap,
    String? existingCartItemId,
  });

  /// Removes a specific item ([cartItemId]) from the user's server cart ([cartId]).
  Future<void> removeCartItem({
    required String userId,
    required String cartId, // The ID of the user_carts record
    required String cartItemId,
  });

  /// Applies a promotional code ([promoCodeText]) to the user's server cart ([cartId]).
  /// Returns the updated cart.
  Future<ClientCart?> applyPromoCodeToCart({
    required String userId,
    required String cartId, // The ID of the user_carts record
    required String promoCodeText,
  });

  /// Removes any applied promotional code from the user's server cart ([cartId]).
  /// Returns the updated cart.
  Future<ClientCart?> removePromoCodeFromCart({
    required String userId,
    required String cartId, // The ID of the user_carts record
  });

  /// Clears all items from the user's active server cart ([cartId]).
  Future<void> clearUserCart({
    required String userId,
    required String cartId, // The ID of the user_carts record
  });

  /// Placeholder: Merges local cart items to the server cart for the [userId].
  /// This is a complex operation and the exact implementation depends on the server-side merge strategy.
  /// Returns the merged server cart.
  Future<ClientCart?> mergeCartItemsToServer({
    required String userId,
    required List<ClientCartItem> localItems, // The client-side models to merge
  });

  // TODO: Consider adding methods for:
  // - Fetching promo code details by ID or code string for client-side display.
  // - Fetching participant custom field definitions for an event/product.
  // - Creating payment intent (this will likely call an Edge Function, not RPC).
}

/// Implementation of [BookingRepository] using Supabase RPC calls.
class BookingRepositoryImpl implements BookingRepository {
  final SupabaseClient _supabaseClient;

  BookingRepositoryImpl({required SupabaseClient supabaseClient})
      : _supabaseClient = supabaseClient;

  /// Helper to handle RPC responses, check for errors, and parse data.
  Future<T> _handleRpcResponse<T>(
    String functionName,
    Future<dynamic> rpcCall,
    T Function(dynamic data) parser, {
    T? defaultValueOnNullResponse,
  }) async {
    try {
      final response = await rpcCall;

      if (response == null) {
        if (defaultValueOnNullResponse != null) return defaultValueOnNullResponse;
        print('RPC Error: $functionName returned null unexpectedly.');
        throw ServerException('RPC Error: $functionName returned null response.');
      }

      // Check if the response itself is an error object from the RPC function
      if (response is Map<String, dynamic> && response.containsKey('error')) {
        final error = response['error']?.toString().toLowerCase() ?? '';
        final errorMessage = response['error_message'] ?? response['error'];
        print('RPC Error from $functionName: $error - $errorMessage');
        if (error.contains('unauthorized') || error.contains('401')) {
          throw UnauthorizedException(errorMessage?.toString() ?? 'Unauthorized');
        }
        throw ServerException(
            'Failed during $functionName: ${errorMessage ?? error}');
      }

      return parser(response);
    } on PostgrestException catch (e) {
      print('PostgrestException in $functionName: ${e.message}');
      if (e.code == '401' || e.message.toLowerCase().contains('unauthorized')) {
        throw UnauthorizedException(e.message);
      }
      throw ServerException('Database error in $functionName: ${e.message}', code: e.code);
    } on AuthException catch (e) {
      print('AuthException in $functionName: ${e.message}');
      throw UnauthorizedException(e.message);
    } catch (e) {
      print('Unexpected error in $functionName: $e');
      throw ServerException('An unexpected error occurred: $e');
    }
  }

  @override
  Future<ClientCart?> getActiveUserCart({required String userId}) async {
    return _handleRpcResponse<ClientCart?>(
      'getActiveUserCart',
      _supabaseClient.rpc(
        'get_user_active_cart',
        params: {'p_profile_id': userId},
      ),
      (data) {
        // The RPC returns null for id if cart not found, or the full cart object.
        // The ClientCart.fromJson should handle a map where 'id' might be null.
        if (data is Map<String, dynamic> && data['id'] == null && (data['items'] as List).isEmpty) {
          return null; // No active cart found, RPC returns structure with null id.
        }
        return ClientCart.fromJson(data as Map<String, dynamic>);
      },
      defaultValueOnNullResponse: null, // RPC can return null if something goes very wrong before custom error obj
    );
  }

  @override
  Future<ClientCartItem?> upsertCartItem({
    required String userId,
    String? cartId, // Not directly used by the 'upsert_cart_item' RPC which finds/creates cart by profile_id
    required String baseProductId,
    String? attendeeName,
    List<Map<String, dynamic>>? selectedAddonsJsonMap,
    Map<String, dynamic>? customFormDataJsonMap,
    String? existingCartItemId,
  }) async {
     final params = {
      'p_profile_id': userId,
      'p_base_product_id': baseProductId,
      'p_attendee_name': attendeeName,
      'p_selected_addons_json': selectedAddonsJsonMap ?? [], // Ensure it's a list for JSONB array
      'p_custom_form_data_json': customFormDataJsonMap ?? {}, // Ensure it's an object for JSONB
      'p_existing_cart_item_id': existingCartItemId,
    };
    // The RPC now directly takes p_profile_id and handles finding/creating the cart.
    // It also takes selected_addons_json and custom_form_data_json.

    return _handleRpcResponse<ClientCartItem?>(
      'upsertCartItem',
      _supabaseClient.rpc('upsert_cart_item', params: params),
      (data) => ClientCartItem.fromJson(data as Map<String, dynamic>),
      defaultValueOnNullResponse: null,
    );
  }

  @override
  Future<void> removeCartItem({
    required String userId,
    required String cartId, // RPC 'remove_cart_item' uses p_profile_id to find cart, cartId for item verification.
                             // The RPC verifies item belongs to user's active cart.
    required String cartItemId,
  }) async {
    // The RPC 'remove_cart_item' internally finds the active cart using p_profile_id.
    // It uses p_cart_item_id to identify the item.
    // No specific parsing needed for a void return. The helper will throw on error.
    await _handleRpcResponse<void>(
      'removeCartItem',
      _supabaseClient.rpc(
        'remove_cart_item',
        params: {
          'p_profile_id': userId,
          'p_cart_item_id': cartItemId,
        },
      ),
      (data) {}, // No data to parse for void
    );
  }

  @override
  Future<ClientCart?> applyPromoCodeToCart({
    required String userId,
    required String cartId, // RPC 'apply_promo_to_cart' uses p_profile_id to find cart.
                             // cartId isn't directly a param for this RPC, but good to have for context.
    required String promoCodeText,
  }) async {
    // The RPC 'apply_promo_to_cart' uses p_profile_id to find the active cart.
    // It takes p_promo_code_text.
    return _handleRpcResponse<ClientCart?>(
      'applyPromoCodeToCart',
      _supabaseClient.rpc(
        'apply_promo_to_cart',
        params: {
          'p_profile_id': userId,
          'p_promo_code_text': promoCodeText,
        },
      ),
      (data) => ClientCart.fromJson(data as Map<String, dynamic>),
      defaultValueOnNullResponse: null,
    );
  }

  @override
  Future<ClientCart?> removePromoCodeFromCart({
    required String userId,
    required String cartId, // RPC 'remove_promo_from_cart' uses p_profile_id.
  }) async {
    // The RPC 'remove_promo_from_cart' uses p_profile_id to find the active cart.
    return _handleRpcResponse<ClientCart?>(
      'removePromoCodeFromCart',
      _supabaseClient.rpc(
        'remove_promo_from_cart',
        params: {'p_profile_id': userId},
      ),
      (data) => ClientCart.fromJson(data as Map<String, dynamic>),
      defaultValueOnNullResponse: null,
    );
  }

  @override
  Future<void> clearUserCart({
    required String userId,
    required String cartId, // RPC 'clear_active_cart' uses p_profile_id.
  }) async {
    // The RPC 'clear_active_cart' uses p_profile_id to find the active cart.
    await _handleRpcResponse<void>(
      'clearUserCart',
      _supabaseClient.rpc(
        'clear_active_cart',
        params: {'p_profile_id': userId},
      ),
      (data) {}, // No data to parse for void
    );
  }

  @override
  Future<ClientCart?> mergeCartItemsToServer({
    required String userId,
    required List<ClientCartItem> localItems,
  }) async {
    // This is a placeholder. A robust merge requires a dedicated server-side strategy.
    // Option 1: A dedicated RPC like 'merge_local_cart(p_profile_id, p_local_items_json)'
    // Option 2: Iterate and call upsertCartItem for each localItem. Less atomic.

    print("BookingRepository: mergeCartItemsToServer called. THIS IS A PLACEHOLDER.");
    if (localItems.isEmpty) {
      // If no local items, just fetch the current server cart.
      return getActiveUserCart(userId: userId);
    }

    // Placeholder: Naive approach - try to upsert each item.
    // This doesn't handle conflicts or optimize for atomicity.
    // A proper backend merge function is highly recommended.
    try {
      for (var item in localItems) {
        final addonsJsonMap = item.selectedAddons
            .map((addon) => {'productId': addon.productId, 'quantity': addon.quantity})
            .toList();
        
        // This call might create duplicates if item already exists on server from a previous session
        // and IDs don't match. A true merge needs more sophisticated logic on the server.
        await upsertCartItem(
          userId: userId,
          baseProductId: item.baseProductId,
          attendeeName: item.attendeeName,
          selectedAddonsJsonMap: addonsJsonMap,
          customFormDataJsonMap: item.customFormData,
          // existingCartItemId: null, // Assuming these are new additions from local
        );
      }
      // After attempting to add all local items, fetch the definitive server cart.
      return getActiveUserCart(userId: userId);
    } catch (e) {
      print("Error during placeholder merge: $e");
      // Fallback to just loading the server cart on error
      return getActiveUserCart(userId: userId);
    }
    // throw UnimplementedError('mergeCartItemsToServer is not fully implemented with a robust server strategy yet.');
  }
}