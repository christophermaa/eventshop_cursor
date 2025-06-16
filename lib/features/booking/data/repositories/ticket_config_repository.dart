// lib/features/booking/data/repositories/ticket_config_repository.dart
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';

/// Abstract interface for fetching ticket configuration data such as available tiers and add-ons.
abstract class TicketConfigRepository {
  Future<EventModel?> fetchEventById(String eventId);
  Future<List<ProductModel>> fetchAvailableTiers(String baseProductId, String? eventId);
  Future<List<ProductModel>> fetchAvailableAddons(String forProductId, String? eventId);
  Future<ProductModel?> fetchProductById(String productId);
}

/// Supabase implementation of TicketConfigRepository.
class SupabaseTicketConfigRepository implements TicketConfigRepository {
  final SupabaseClient _supabaseClient;
  final DateTime _now;

  SupabaseTicketConfigRepository({required SupabaseClient supabaseClient, DateTime? now})
      : _supabaseClient = supabaseClient,
        _now = now ?? DateTime.parse('2025-06-08T22:13:44+03:00'); // fallback to provided local time

  @override
  Future<List<ProductModel>> fetchAvailableTiers(String baseProductId, String? eventId) async {
    // baseProductId is the ID of the main event product, eventId is its associated event_id.
    // Tiers are products associated with the eventId and of type ticketTier.
    if (eventId == null) {
      print('[SupabaseTicketConfigRepository] Event ID is null, cannot fetch tiers.');
      return []; // Return empty list if eventId is not available
    }
    try {
      final response = await _supabaseClient
          .from('products')
          .select()
          .eq('event_id', eventId) // Changed to filter by event_id
          .eq('type', ProductTypeEnum.ticketTier.toJsonValue())
          .eq('is_active', true)
          // Sale period logic: sale_start_datetime IS NULL OR <= now, sale_end_datetime IS NULL OR >= now
          .or('sale_start_datetime.is.null,sale_start_datetime.lte.${_now.toIso8601String()}')
          .or('sale_end_datetime.is.null,sale_end_datetime.gte.${_now.toIso8601String()}')
          .order('display_order', ascending: true);
      final List<Map<String, dynamic>> data = response;
      return data.map((item) => ProductModel.fromJson(item)).toList();
    } on PostgrestException catch (e) {
      print('[SupabaseTicketConfigRepository] PostgrestException fetching tiers: ${e.message}');
      throw Exception('Failed to fetch ticket tiers: ${e.message}');
    } catch (e) {
      print('[SupabaseTicketConfigRepository] Exception fetching tiers: $e');
      throw Exception('Failed to fetch ticket tiers: $e');
    }
  }

  @override
  Future<List<ProductModel>> fetchAvailableAddons(String forProductId, String? eventId) async {
    if (eventId == null) {
      print('[SupabaseTicketConfigRepository] Event ID is null, cannot fetch addons effectively.');
      return [];
    }
    try {
      final List<String> addonTypes = [
        ProductTypeEnum.addonActivity.toJsonValue(),
        ProductTypeEnum.addonRental.toJsonValue(),
        ProductTypeEnum.addonService.toJsonValue(),
        ProductTypeEnum.addonFoodBev.toJsonValue(),
        ProductTypeEnum.merchandiseEvent.toJsonValue(),
      ];
      // Add-ons: event-wide (parent_product_id IS NULL) or specific (parent_product_id == forProductId)
      final response = await _supabaseClient
          .from('products')
          .select()
          .eq('event_id', eventId)
          .inFilter('type', addonTypes)
          .eq('is_active', true)
          .or('sale_start_datetime.is.null,sale_start_datetime.lte.${_now.toIso8601String()}')
          .or('sale_end_datetime.is.null,sale_end_datetime.gte.${_now.toIso8601String()}')
          .or('parent_product_id.is.null,parent_product_id.eq.$forProductId')
          .order('display_order', ascending: true);
      final List<Map<String, dynamic>> data = response;
      return data.map((item) => ProductModel.fromJson(item)).toList();
    } on PostgrestException catch (e) {
      print('[SupabaseTicketConfigRepository] PostgrestException fetching addons: ${e.message}');
      throw Exception('Failed to fetch addons: ${e.message}');
    } catch (e) {
      print('[SupabaseTicketConfigRepository] Exception fetching addons: $e');
      throw Exception('Failed to fetch addons: $e');
    }
  }

  @override
  Future<EventModel?> fetchEventById(String eventId) async {
    try {
      final response = await _supabaseClient
          .from('events')
          .select()
          .eq('id', eventId)
          .maybeSingle();

      if (response == null) {
        return null;
      }

      return EventModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('[SupabaseTicketConfigRepository] PostgrestException fetching event: ${e.message}');
      throw Exception('Failed to fetch event details: ${e.message}');
    } catch (e) {
      print('[SupabaseTicketConfigRepository] Exception fetching event: $e');
      throw Exception('Failed to fetch event details: $e');
    }
  }

  @override
  Future<ProductModel?> fetchProductById(String productId) async {
    try {
      final response = await _supabaseClient
          .from('products')
          .select()
          .eq('id', productId)
          .eq('is_active', true)
          // Optional: Consider sale period logic if relevant for fetching a single product context
          // .or('sale_start_datetime.is.null,sale_start_datetime.lte.${_now.toIso8601String()}')
          // .or('sale_end_datetime.is.null,sale_end_datetime.gte.${_now.toIso8601String()}')
          .maybeSingle(); // Use maybeSingle as product might not exist or not be active

      if (response == null) {
        print('[SupabaseTicketConfigRepository] Product with ID $productId not found or not active.');
        return null;
      }
      return ProductModel.fromJson(response);
    } on PostgrestException catch (e) {
      print('[SupabaseTicketConfigRepository] PostgrestException fetching product by ID $productId: ${e.message}');
      throw Exception('Failed to fetch product by ID: ${e.message}');
    } catch (e) {
      print('[SupabaseTicketConfigRepository] Exception fetching product by ID $productId: $e');
      throw Exception('Failed to fetch product by ID: $e');
    }
  }
}
