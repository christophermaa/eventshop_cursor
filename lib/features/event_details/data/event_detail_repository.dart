import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import '../../../../shared/models/event_detail_models.dart';
import 'package:eventshop_cursor/shared/models/faq_model.dart';

/// Repository for fetching event detail data.
class EventDetailRepository {
  final SupabaseClient supabaseClient;

  EventDetailRepository({required this.supabaseClient});

  /// Fetches full details for a specific event by its ID.
  /// Joins with trip_details, itinerary_items, and products.
  Future<FullEventDetailModel?> getEventDetailById(String eventId) async {
    try {
      final response = await supabaseClient
          .from('events')
          .select('*, trip_details(*), itinerary_items(*), products(*)')
          .eq('id', eventId)
          .maybeSingle(); // Use maybeSingle to handle null without throwing

      if (response == null) {
        print('Event with ID $eventId not found.');
        return null;
      }
      print('Raw Supabase response for event ID $eventId: $response');
      return FullEventDetailModel.fromJson(response);
    } catch (e) {
      print('Error fetching event details by ID $eventId: $e\nStackTrace: ${e is Error ? e.stackTrace : StackTrace.current}');
      if (e is TypeError) {
        throw UnexpectedException(
          'Data parsing error for event ID $eventId: ${e.toString()}', 
          e.stackTrace ?? StackTrace.current
        );
      }
      throw UnexpectedException(
        'Failed to load event details for ID $eventId: $e',
        e is Error ? e.stackTrace : StackTrace.current
      );
    }
  }

  /// Fetches full details for a specific event by its slug.
  /// Joins with trip_details, itinerary_items, and products.
  Future<FullEventDetailModel?> getEventDetailBySlug(String eventSlug) async {
    try {
      final response = await supabaseClient
          .from('events')
          .select('*, trip_details(*), itinerary_items(*), products(*)')
          .eq('slug', eventSlug) // Query by slug
          .maybeSingle(); // Use maybeSingle to handle null gracefully

      if (response == null) {
        print('Event with slug $eventSlug not found.');
        return null; // Return null if not found
      }
      // Print raw response for debugging
      print('Raw Supabase response for event slug $eventSlug: $response');
      return FullEventDetailModel.fromJson(response);
    } catch (e) {
      // Log or handle error appropriately
      print('Error fetching event details by slug $eventSlug: $e\nStackTrace: ${e is Error ? e.stackTrace : StackTrace.current}');
      if (e is TypeError) {
        throw UnexpectedException(
          'Data parsing error for event slug $eventSlug: ${e.toString()}',
          e.stackTrace ?? StackTrace.current
        );
      }
      throw UnexpectedException(
        'Failed to load event details for slug $eventSlug: $e',
        e is Error ? e.stackTrace : StackTrace.current
      );
    }
  }

  /// Fetches FAQs for a specific event by its ID.
  Future<List<FaqModel>> getFaqsForEvent(String eventId) async {
    try {
      final response = await supabaseClient
          .from('event_faqs')
          .select()
          .eq('event_id', eventId)
          .order('sort_order', ascending: true)
          .then((res) => res);

      final data = response as List<dynamic>? ?? [];
      return data.map((item) => FaqModel.fromMap(item as Map<String, dynamic>)).toList();
    } catch (e) {
      throw UnexpectedException(
        'Failed to load FAQs for event: $e',
        e is Error ? e.stackTrace : StackTrace.current,
      );
    }
  }
}