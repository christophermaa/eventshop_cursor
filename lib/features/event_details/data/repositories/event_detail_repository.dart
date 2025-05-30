import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';

/// Repository for fetching event detail data using EventModel and TripDetailsModel.
class EventDetailRepository {
  final SupabaseClient supabaseClient;

  EventDetailRepository({required this.supabaseClient});

  /// Fetches event details for a specific event by its ID.
  /// Returns an [EventModel] with a nested [TripDetailsModel] if available.
  Future<EventModel?> getEventDetailById(String? eventId) async {
    assert(eventId != null, 'eventId must not be null');
    if (eventId == null) {
      print('getEventDetailById called with null eventId.');
      return null;
    }
    try {
      final response = await supabaseClient
          .from('events')
          .select('*') // Select all columns from events table
          .eq('id', eventId)
          .maybeSingle();

      if (response == null) {
        print('Event with ID $eventId not found.');
        return null;
      }
      print('Raw Supabase response for event ID $eventId: $response');
      return EventModel.fromJson(response);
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

  /// Fetches event details for a specific event by its slug.
  /// Returns an [EventModel] with a nested [TripDetailsModel] if available.
  Future<EventModel?> getEventDetailBySlug(String? eventSlug) async {
    assert(eventSlug != null, 'eventSlug must not be null');
    if (eventSlug == null) {
      print('getEventDetailBySlug called with null eventSlug.');
      return null;
    }
    try {
      final response = await supabaseClient
          .from('events')
          .select('*') // Select all columns from events table
          .eq('slug', eventSlug)
          .maybeSingle();

      if (response == null) {
        print('Event with slug $eventSlug not found.');
        return null;
      }
      print('Raw Supabase response for event slug $eventSlug: $response');
      return EventModel.fromJson(response);
    } catch (e) {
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

  /// Fetches trip details for a specific event by its ID.
  /// Assumes a one-to-one relationship where trip_details.event_id references events.id.
  Future<TripDetailsModel?> fetchTripDetailsForEvent(String eventId) async {
    try {
      final response = await supabaseClient
          .from('trip_details')
          .select('*')
          .eq('event_id', eventId) // Assuming foreign key is event_id
          .maybeSingle();

      if (response == null) {
        print('TripDetails for event ID $eventId not found.');
        return null;
      }
      return TripDetailsModel.fromJson(response);
    } catch (e) {
      print('Error fetching TripDetails for event ID $eventId: $e\nStackTrace: ${e is Error ? e.stackTrace : StackTrace.current}');
      if (e is TypeError) {
        throw UnexpectedException(
          'Data parsing error for TripDetails, event ID $eventId: ${e.toString()}', 
          e.stackTrace ?? StackTrace.current
        );
      }
      throw UnexpectedException(
        'Failed to load TripDetails for event ID $eventId: $e',
        e is Error ? e.stackTrace : StackTrace.current
      );
    }
  }
}