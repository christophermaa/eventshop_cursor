import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/enums/activity_level_enum.dart';
import 'package:eventshop_cursor/shared/models/enums/tour_type_enum.dart';
import '../models/event_filter_model.dart';
import '../models/event_model.dart';
import 'event_discovery_repository.dart';

/// Implementation of [EventDiscoveryRepository] using Supabase as the data source.
class EventDiscoveryRepositoryImpl implements EventDiscoveryRepository {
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
    // Calculate offset from page and limit for Supabase pagination
    // Page is 1-indexed from BLoC, offset is 0-indexed for Supabase
    final int offset = (page - 1) * limit;

    try {
      const String selectQuery = '''
        id,
        organization_id,
        created_by_profile_id,
        title,
        slug,
        description_html,
        short_summary,
        primary_category_id,
        status,
        start_datetime,
        end_datetime,
        timezone,
        is_online_event,
        online_event_url,
        location_name,
        location_address_street,
        location_address_city,
        location_address_postal_code,
        location_address_country_code,
        location_coordinates,
        main_image_url,
        video_url,
        capacity,
        is_free,
        lowest_ticket_price_cents,
        visibility,
        published_at,
        created_at,
        updated_at,
        primary_category:categories!primary_category_id(primary_category_name:name),
        secondary_categories:event_categories!inner(category_id:categories!inner(name)),
        trip_details:trip_details(
          destination_city,
          destination_country_code,
          key_destinations_summary,
          itinerary_summary_html,
          transport_overview_short,
          accommodation_overview_short,
          includes_transport,
          includes_accommodation,
          min_age_requirement,
          min_group_size,
          max_group_size,
          private_booking_possible,
          tour_type,
          activity_level,
          guide_languages,
          meeting_point_details,
          ending_point_details,
          key_information_sections
        )
      ''';

      var query = _supabaseClient.from('events').select(selectQuery);

      // Apply filters from EventFilterModel
      if (filters.categoryIds != null && filters.categoryIds!.isNotEmpty) {
        query = query.inFilter('primary_category_id', filters.categoryIds!.toList());
      }

      if (filters.tourTypes != null && filters.tourTypes!.isNotEmpty) {
        final tourTypeDbValues = filters.tourTypes!.map((e) => e.dbValue).toList();
        query = query.inFilter('trip_details.tour_type', tourTypeDbValues);
      }

      if (filters.activityLevels != null && filters.activityLevels!.isNotEmpty) {
        final activityLevelDbValues = filters.activityLevels!.map((e) => e.dbValue).toList();
        query = query.inFilter('trip_details.activity_level', activityLevelDbValues);
      }

      if (filters.dateRange != null) {
        query = query
            .gte('start_datetime', filters.dateRange!.start.toIso8601String())
            .lte('end_datetime', filters.dateRange!.end.toIso8601String());
      }

      if (filters.priceRange != null) {
        if (filters.priceRange!.minPriceCents != null) {
          query = query.gte('lowest_ticket_price_cents', filters.priceRange!.minPriceCents!);
        }
        if (filters.priceRange!.maxPriceCents != null) {
          query = query.lte('lowest_ticket_price_cents', filters.priceRange!.maxPriceCents!);
        }
      }
      
      if (filters.searchTerm != null && filters.searchTerm!.isNotEmpty) {
        // Basic search: adapt to your FTS setup or use .ilike for simple cases
        // This is a placeholder for a simple search on title. For robust search, FTS is recommended.
        query = query.ilike('title', '%${filters.searchTerm}%');
      }

      // Apply pagination and ordering
      final responseData = await query
          .range(offset, offset + limit - 1)
          .order('start_datetime', ascending: true);

      if (responseData is! List) {
        return Left(DatabaseException(
            'Unexpected response format: Expected a List, got ${responseData.runtimeType}'));
      }
      final List<Map<String, dynamic>> data = responseData.cast<Map<String, dynamic>>();

      final List<EventModel> events = [];
      for (var itemData in data) {
        final Map<String, dynamic> processedData = {...itemData};

        // Ensure secondary_categories are filtered to exclude the primary category ID if it appears
        if (processedData['secondary_categories'] is List && processedData['primary_category_id'] != null) {
          final primaryCatId = processedData['primary_category_id'] as String;
          (processedData['secondary_categories'] as List<dynamic>).removeWhere(
            (categoryEntry) => categoryEntry is Map && categoryEntry['category_id'] == primaryCatId
          );
        }

        if (processedData['trip_details'] is List &&
            (processedData['trip_details'] as List).isEmpty) {
          processedData['trip_details'] = null;
        } else if (processedData['trip_details'] is List &&
            (processedData['trip_details'] as List).isNotEmpty) {
          processedData['trip_details'] = (processedData['trip_details'] as List).first;
        }

        if (processedData['trip_details'] != null &&
            processedData['trip_details'] is! Map<String, dynamic>) {
          print(
              'Warning: trip_details was present but not a valid map. Value: ${processedData['trip_details']}');
          processedData['trip_details'] = null;
        }

        try {
          events.add(EventModel.fromJson(processedData));
        } catch (e, s) {
          print('Error parsing individual event item: $e\n$s');
          return Left(DatabaseException(
              'Failed to parse an event item: ${e.toString()}', s));
        }
      }
      return Right(events);
    } on PostgrestException catch (e, s) {
      return Left(DatabaseException(
          'Supabase error fetching events: ${e.message} (Code: ${e.code})', s));
    } on FormatException catch (e, s) {
      return Left(DatabaseException(
          'Data format error fetching events: ${e.message}', s));
    } catch (e, s) {
      return Left(UnexpectedException(
          'An unexpected error occurred fetching events: ${e.toString()}', s));
    }
  }
} 