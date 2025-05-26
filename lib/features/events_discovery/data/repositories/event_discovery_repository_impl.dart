import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import '../models/event_filter_model.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import './event_discovery_repository.dart';

/// Implementation of [EventDiscoveryRepository] using Supabase as the data source.
class EventDiscoveryRepositoryImpl extends EventDiscoveryRepository {
  final SupabaseClient _supabaseClient;

  /// Creates an instance of [EventDiscoveryRepositoryImpl].
  ///
  /// Requires a [SupabaseClient] for database interactions.
  EventDiscoveryRepositoryImpl({required SupabaseClient supabaseClient})
      : _supabaseClient = supabaseClient;

  @override
  Future<Either<AppException, List<EventModel>>> fetchEvents({
    required EventFilterModel filters,
    required int page,
    required int limit,
  }) async {
    try {
      final Map<String, dynamic> params = {
        'p_page': page,
        'p_limit': limit,
        'p_search_term': filters.searchTerm, // Though discovery typically doesn't use a global search term like this
        'p_category_ids': (filters.categoryIds != null && filters.categoryIds!.isNotEmpty)
            ? filters.categoryIds!.toList()
            : null,
        'p_date_start': filters.dateRange?.start.toIso8601String(),
        'p_date_end': filters.dateRange?.end.toIso8601String(),
        'p_min_price_cents': filters.priceRange?.minPriceCents,
        'p_max_price_cents': filters.priceRange?.maxPriceCents,
        // 'p_tour_types': filters.tourTypes?.map((e) => e.name).toList(), // Add if function supports
        // 'p_activity_levels': filters.activityLevels?.map((e) => e.name).toList(), // Add if function supports
      };

      // Remove null value keys to use SQL function defaults
      params.removeWhere((key, value) => value == null);

      final List<dynamic> RpcResponse = await _supabaseClient.rpc(
        'get_events_with_details',
        params: params,
      );
      
      // The RPC returns a list of JSON objects (already parsed by the client)
      final List<Map<String, dynamic>> data = RpcResponse.cast<Map<String, dynamic>>();

      final List<EventModel> events =
          data.map((json) => EventModel.fromJson(json)).toList();
      
      // Client-side filtering is no longer needed as the SQL function handles it.
      
      return Right(events);
    } on PostgrestException catch (e, s) {
      return Left(DatabaseException('Supabase RPC Error: ${e.message} (Code: ${e.code})', s));
    } catch (e, s) {
      return Left(UnexpectedException('Failed to fetch events via RPC: ${e.toString()}', s));
    }
  }

  @override
  Future<Either<AppException, EventModel>> fetchEventById(String eventId) async {
    // fetchEventById might still use the direct query if the RPC is only for lists,
    // or you could create/modify the RPC to fetch a single event by ID.
    // For now, keeping the direct query, but ensure trip_details is handled consistently (i.e. removed or explicitly nulled).
    try {
      final Map<String, dynamic> data = await _supabaseClient
          .from('events')
          .select('''
            *,
            organizations (name, logo_url),
            categories!primary_category_id (id, name, slug),
            event_categories ( categories (id, name, slug) )
            // trip_details would be explicitly selected as null if EventModel expects it 
            // or ensure EventModel.fromJson handles its absence gracefully if not present.
          ''')
          .eq('id', eventId)
          .single();
      
      // Manually add a null trip_details if your EventModel.fromJson expects it
      // This ensures consistency with the RPC which also returns trip_details: null
      data['trip_details'] = null;

      final EventModel event = EventModel.fromJson(data);
      return Right(event);
    } on PostgrestException catch (e, s) {
       if (e.code == 'PGRST116') { // Not found code
        return Left(NotFoundException('Event with ID $eventId not found.',s));
      }
      return Left(DatabaseException('Supabase Error: ${e.message} (Code: ${e.code})',s));
    } catch (e, s) {
      return Left(UnexpectedException('Failed to fetch event by ID: ${e.toString()}', s));
    }
  }

  @override
  Future<Either<AppException, List<EventModel>>> fetchRankedEvents({
    required RankedEventListType? type,
    required int page,
    required int limit,
  }) async {
    try {
      // Determine sort parameter for the SQL function based on type
      String? sortBy;
      if (type != null) {
        switch (type) {
          case RankedEventListType.popular:
            sortBy = 'popularity'; // You may need to implement this in your SQL function
            break;
          case RankedEventListType.upcoming:
            sortBy = 'upcoming'; // Sort by soonest startDatetime
            break;
          case RankedEventListType.onSale:
            sortBy = 'on_sale'; // Sort by events with tickets on sale
            break;
        }
      }

      final Map<String, dynamic> params = {
        'p_page': page,
        'p_limit': limit,
        if (sortBy != null) 'p_sort': sortBy, // Only add if not null
      };
      params.removeWhere((key, value) => value == null);

      final List<dynamic> RpcResponse = await _supabaseClient.rpc(
        'get_events_with_details',
        params: params,
      );
      final List<Map<String, dynamic>> data = RpcResponse.cast<Map<String, dynamic>>();
      final List<EventModel> events = data.map((json) => EventModel.fromJson(json)).toList();
      return Right(events);
    } on PostgrestException catch (e, s) {
      return Left(DatabaseException('Supabase RPC Error: [${e.message} (Code: ${e.code})', s));
    } catch (e, s) {
      return Left(UnexpectedException('Failed to fetch ranked events via RPC: [${e.toString()}', s));
    }
  }
} 