import 'package:dartz/dartz.dart';

import '../../../../core/error_handling/app_exception.dart';
import '../models/event_filter_model.dart';
import '../models/event_model.dart';

/// Abstract repository for discovering events.
///
/// This interface defines the contract for fetching event data, supporting
/// pagination and filtering.
abstract class EventDiscoveryRepository {
  /// Fetches a paginated list of events based on optional filter criteria.
  ///
  /// Parameters:
  ///   - [limit]: The maximum number of events to fetch.
  ///   - [offset]: The number of events to skip (for pagination).
  ///   - [filter]: An optional [EventFilterModel] to apply filters to the query.
  ///
  /// Returns:
  ///   A [Future] that resolves to an `Either` type:
  ///   - `Right(List<EventModel>)` if the fetch is successful, containing the list of events.
  ///   - `Left(AppException)` if an error occurs during fetching or parsing.
  ///
  /// Implementations of this method should handle communication with the data source
  /// (e.g., Supabase), apply filters and pagination, parse the results into [EventModel]
  /// instances, and manage any potential errors by returning an appropriate [AppException].
  Future<Either<AppException, List<EventModel>>> fetchEvents({
    required int limit,
    required int offset,
    EventFilterModel? filter,
  });

  // Potential future methods:
  // Future<Either<AppException, EventModel>> fetchEventById(String eventId);
  // Future<Either<AppException, List<CategoryModel>>> fetchCategories();
  // Future<Either<AppException, List<EventModel>>> fetchFeaturedEvents();
} 