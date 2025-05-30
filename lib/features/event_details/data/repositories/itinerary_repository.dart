import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/shared/models/itinerary_item_model.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';

/// Repository for fetching itinerary items for an event.
class ItineraryRepository {
  final SupabaseClient supabaseClient;

  ItineraryRepository({required this.supabaseClient});

  /// Fetches all itinerary items for a given event ID, ordered by day and start time.
  Future<List<ItineraryItemModel>> fetchItineraryItems(String eventId) async {
    try {
      final response = await supabaseClient
          .from('itinerary_items')
          .select()
          .eq('event_id', eventId)
          .order('day_number', ascending: true)
          .order('start_time', ascending: true);

      if (response == null) {
        return [];
      }
      return (response as List)
          .map((json) => ItineraryItemModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw AppException('Failed to fetch itinerary items: $e');
    }
  }
}
