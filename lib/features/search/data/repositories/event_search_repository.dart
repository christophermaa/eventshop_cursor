import 'package:dartz/dartz.dart';

import '../../../../core/error_handling/app_exception.dart';
import '../models/event_filter_model.dart'; // Path relative to new location is fine
import '../../../../shared/models/event_model.dart'; // UPDATED IMPORT for shared EventModel

/// Abstract repository for searching events.
///
/// This interface defines the contract for fetching event data based on search criteria,
/// supporting pagination and filtering, aligning with BLoC pagination strategies.
abstract class EventSearchRepository { // RENAMED CLASS
  /// Fetches a paginated list of events based on filter and search criteria.
  ///
  /// Parameters:
  ///   - [searchTerm]: An optional string for text-based search on event titles, descriptions, etc.
  ///   - [filters]: An [EventFilterModel] to apply filters to the query.
  ///   - [page]: The page number to fetch (1-indexed).
  ///   - [limit]: The maximum number of events to fetch per page.
  ///
  /// Returns:
  ///   A [Future] that resolves to an `Either` type:
  ///   - `Right(List<EventModel>)` if the fetch is successful.
  ///   - `Left(AppException)` if an error occurs.
  Future<Either<AppException, List<EventModel>>> searchEvents({
    String? searchTerm, // ADDED searchTerm parameter
    required EventFilterModel filters,
    required int page,
    required int limit,
  });

  // Potential future methods:
  // Future<Either<AppException, EventModel>> fetchEventById(String eventId);
  // Future<Either<AppException, List<CategoryModel>>> fetchCategories(); // This is now separate CategoryRepository
  // Future<Either<AppException, List<EventModel>>> fetchFeaturedEvents();
} 