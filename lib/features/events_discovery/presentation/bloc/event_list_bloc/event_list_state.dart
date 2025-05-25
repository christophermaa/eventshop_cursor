part of 'event_list_bloc.dart';

// Imports will be in event_list_bloc.dart

/// Enum representing the status of the EventListBloc operations.
enum EventListStatus {
  initial,
  loading,        // Fetching initial list
  success,        // Successfully loaded/updated events
  failure,        // An error occurred
  loadingMore,    // Fetching next page for pagination
}

@immutable
class EventListState extends Equatable {
  const EventListState({
    this.status = EventListStatus.initial,
    this.events = const [],
    this.appliedFilters = const EventFilterModel.initial(), // Store the filters used for this list
    this.hasReachedMax = false,
    this.currentPage = 0, // 0 for initial, 1 for first page fetched, etc.
    this.error,
  });

  /// The current operational status of the BLoC.
  final EventListStatus status;

  /// The current list of loaded events.
  final List<EventModel> events;

  /// The filter criteria that resulted in the current list of [events].
  final EventFilterModel appliedFilters;

  /// Flag to indicate if all events have been loaded (for pagination).
  final bool hasReachedMax;

  /// The current page number of the loaded events (for pagination).
  final int currentPage;

  /// Holds error information if the status is [EventListStatus.failure].
  final AppException? error;

  EventListState copyWith({
    EventListStatus? status,
    List<EventModel>? events,
    EventFilterModel? appliedFilters,
    bool? hasReachedMax,
    int? currentPage,
    AppException? error,
    bool? clearError, // Helper to explicitly clear the error
  }) {
    return EventListState(
      status: status ?? this.status,
      events: events ?? this.events,
      appliedFilters: appliedFilters ?? this.appliedFilters,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
      error: clearError == true ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
        status,
        events,
        appliedFilters,
        hasReachedMax,
        currentPage,
        error,
      ];
} 