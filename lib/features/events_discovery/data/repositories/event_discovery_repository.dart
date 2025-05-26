import 'package:dartz/dartz.dart';

import '../../../../core/error_handling/app_exception.dart';
import '../models/event_filter_model.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';

/// Enum for ranked/sorted event list types.
enum RankedEventListType { popular, upcoming, onSale }

/// Abstract repository for discovering events.
///
/// This interface defines the contract for fetching event data, supporting
/// pagination and filtering, aligning with BLoC pagination strategies.
abstract class EventDiscoveryRepository {
  /// Fetches a paginated list of events based on filter criteria.
  ///
  /// Parameters:
  ///   - [filters]: An [EventFilterModel] to apply filters to the query.
  ///   - [page]: The page number to fetch (1-indexed).
  ///   - [limit]: The maximum number of events to fetch per page.
  ///
  /// Returns:
  ///   A [Future] that resolves to an `Either` type:
  ///   - `Right(List<EventModel>)` if the fetch is successful.
  ///   - `Left(AppException)` if an error occurs.
  Future<Either<AppException, List<EventModel>>> fetchEvents({
    required EventFilterModel filters,
    required int page,
    required int limit,
  });

  /// Fetches a single event by its ID.
  /// (This might be needed for a hero section or if a carousel needs full event details not in a list fetch)
  ///
  /// Returns a [Future] of [Either] an [AppException] or a single [EventModel].
  Future<Either<AppException, EventModel>> fetchEventById(String eventId);

  /// Fetches a ranked/sorted list of events for a given type (e.g., popular, upcoming, on sale).
  /// [type]: The ranking/sorting type. If null, disables sorting (for UI testing or default list).
  /// [page]: The page number to fetch (1-indexed).
  /// [limit]: The maximum number of events to fetch per page.
  Future<Either<AppException, List<EventModel>>> fetchRankedEvents({
    required RankedEventListType? type,
    required int page,
    required int limit,
  });

  // Potential future methods:
  // Future<Either<AppException, List<CategoryModel>>> fetchCategories();
  // Future<Either<AppException, List<EventModel>>> fetchFeaturedEvents();
} 