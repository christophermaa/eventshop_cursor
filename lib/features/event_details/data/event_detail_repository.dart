import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/models/event_detail_models.dart';

/// Repository for fetching event detail data.
class EventDetailRepository {
  final SupabaseClient supabaseClient;

  EventDetailRepository({required this.supabaseClient});

  /// Fetches full details for a specific event by its ID.
  /// Joins with trip_details, itinerary_items, and products.
  Future<FullEventDetailModel> getEventDetails(String eventId) async {
    try {
      // Fetch event details and join related tables
      final response = await supabaseClient
          .from('events')
          .select(
              '*, trip_details(*), itinerary_items(*), products(*)') // Select all from event and join related tables, corrected products join
          .eq('id', eventId)
          .single(); // Expecting a single result

      // Print raw response for debugging
      print('Raw Supabase response for event $eventId: $response');

      if (response != null) {
        // Assuming the response structure matches the FullEventDetailModel
        // and the joined data is nested correctly.
        // Supabase typically returns joined data as nested JSON.
        return FullEventDetailModel.fromJson(response);
      } else {
        throw Exception('Event with ID $eventId not found');
      }
    } catch (e) {
      // Log or handle error appropriately
      print('Error fetching event details: $e');
      throw Exception('Failed to load event details: $e');
    }
  }
} 