import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';

/// Repository for fetching products related to an event.
/// Handles Supabase queries and error handling for the products table.
class ProductRepository {
  final SupabaseClient supabaseClient;

  /// Creates a ProductRepository with the given Supabase client.
  ProductRepository({required this.supabaseClient});

  /// Fetches all products for a given eventId.
  /// Returns a list of ProductModel, or throws on error.
  Future<List<ProductModel>> getProductsForEvent(String eventId) async {
    try {
      final response = await supabaseClient
          .from('products')
          .select()
          .eq('event_id', eventId)
          .order('display_order', ascending: true)
          .order('name', ascending: true);

      if (response == null || response is! List) {
        throw Exception('Unexpected response from Supabase.');
      }
      return response
          .map((json) => ProductModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      // Log error or send to error reporting service if needed
      rethrow;
    }
  }

  /// Optionally, fetch org-wide products (e.g. merchandise not tied to an event)
  Future<List<ProductModel>> getOrgWideProducts(String organizationId) async {
    try {
      final response = await supabaseClient
          .from('products')
          .select()
          .eq('organization_id', organizationId)
          .filter('event_id', 'is', null)
          .order('display_order', ascending: true)
          .order('name', ascending: true);

      if (response == null || response is! List) {
        throw Exception('Unexpected response from Supabase.');
      }
      return response
          .map((json) => ProductModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}
