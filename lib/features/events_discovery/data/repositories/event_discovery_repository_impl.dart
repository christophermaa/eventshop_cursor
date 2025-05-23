import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error_handling/app_exception.dart';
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
    required int limit,
    required int offset,
    EventFilterModel? filter,
  }) async {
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
        organization:organizations(organization_name:name),
        category:categories(primary_category_name:name),
        trip_details:trip_details(*)
      ''';

      // Initialize the query builder
      // The type of `query` will be PostgrestFilterBuilder initially.
      // Subsequent chained calls like .eq() and .range() should also return PostgrestFilterBuilder.
      // .order() returns PostgrestTransformBuilder, which is then awaited.
      var query = _supabaseClient
          .from('events')
          .select(selectQuery);

      // Apply filters if provided
      if (filter != null) {
        if (filter.tourType != null) {
          query = query.eq('trip_details.tour_type', filter.tourType!.toJson());
        }
        if (filter.activityLevel != null) {
          query = query.eq('trip_details.activity_level', filter.activityLevel!.toJson());
        }
      }

      // Apply pagination using range and then chain order before awaiting.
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

          // Flatten organization name
          if (itemData.containsKey('organization') && itemData['organization'] is Map) {
            final orgMap = itemData['organization'] as Map<String, dynamic>;
            if (orgMap.containsKey('organization_name')) {
              processedData['organization_name'] = orgMap['organization_name'];
            }
            processedData.remove('organization');
          }

          // Flatten category name
          if (itemData.containsKey('category') && itemData['category'] is Map) {
            final catMap = itemData['category'] as Map<String, dynamic>;
            if (catMap.containsKey('primary_category_name')) {
              processedData['primary_category_name'] = catMap['primary_category_name'];
            }
            processedData.remove('category'); 
          }
          
          // Process trip_details: ensure it's a Map or null
          if (processedData['trip_details'] is List && (processedData['trip_details'] as List).isEmpty) {
             processedData['trip_details'] = null;
          } else if (processedData['trip_details'] is List && (processedData['trip_details'] as List).isNotEmpty) {
             processedData['trip_details'] = (processedData['trip_details'] as List).first;
          }
          
          if (processedData['trip_details'] != null && processedData['trip_details'] is! Map<String, dynamic>) {
            print('Warning: trip_details was present but not a valid map. Value: ${processedData['trip_details']}');
            processedData['trip_details'] = null;
          }

          try {
            events.add(EventModel.fromJson(processedData));
          } catch (e, s) {
            // Catch parsing errors for a single item and wrap in an AppException
            print('Error parsing individual event item: $e\n$s');
            return Left(DatabaseException('Failed to parse an event item: ${e.toString()}', s));
          }
      }
      return Right(events);

    } on PostgrestException catch (e, s) {
      return Left(DatabaseException('Supabase error fetching events: ${e.message}', s));
    } on FormatException catch (e, s) {
      // This might occur if DateTime.parse fails globally, or if casting fails badly.
      return Left(DatabaseException('Data format error fetching events: ${e.message}', s));
    } catch (e, s) {
      return Left(UnexpectedException('An unexpected error occurred fetching events: ${e.toString()}', s));
    }
  }
} 