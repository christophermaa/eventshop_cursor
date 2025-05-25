import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart'; // New shared import
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import '../models/event_filter_model.dart';
import './event_search_repository.dart'; // Correct interface import

/// Implementation of [EventSearchRepository] using Supabase as the data source.
class EventSearchRepositoryImpl extends EventSearchRepository {
  final SupabaseClient _supabaseClient;

  /// Creates an instance of [EventSearchRepositoryImpl].
  ///
  /// Requires a [SupabaseClient] for database interactions.
  EventSearchRepositoryImpl({required SupabaseClient supabaseClient})
      : _supabaseClient = supabaseClient;

  @override
  Future<Either<AppException, List<EventModel>>> searchEvents({
    String? searchTerm,
    required EventFilterModel filters,
    required int page,
    required int limit,
  }) async {
    try {
      final Map<String, dynamic> params = {
        'p_page': page,
        'p_limit': limit,
        'p_search_term': searchTerm, // Pass the specific search term here
        'p_category_ids': (filters.categoryIds != null && filters.categoryIds!.isNotEmpty)
            ? filters.categoryIds!.toList()
            : null,
        'p_date_start': filters.dateRange?.start.toIso8601String(),
        'p_date_end': filters.dateRange?.end.toIso8601String(),
        'p_min_price_cents': filters.priceRange?.minPriceCents,
        'p_max_price_cents': filters.priceRange?.maxPriceCents,
        // 'p_tour_types': filters.tourTypes?.map((e) => e.name).toList(),
        // 'p_activity_levels': filters.activityLevels?.map((e) => e.name).toList(),
      };

      params.removeWhere((key, value) => value == null);

      final List<dynamic> RpcResponse = await _supabaseClient.rpc(
        'get_events_with_details',
        params: params,
      );

      final List<Map<String, dynamic>> data = RpcResponse.cast<Map<String, dynamic>>();

      List<EventModel> events = data.map((json) => EventModel.fromJson(json)).toList();
      
      // Client-side filtering for categories is no longer needed.

      return Right(events);

    } on PostgrestException catch (e,s) {
      return Left(DatabaseException('Supabase RPC Error: ${e.message} (Code: ${e.code})',s));
    } catch (e,s) {
      return Left(UnexpectedException('Failed to search events via RPC: ${e.toString()}',s));
    }
  }

  // Removed fetchEventById as it's not part of EventSearchRepository specific interface for now
} 